package com.breathflow.app.evenly

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.media.MediaActionSound
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.util.Size
import android.view.View
import androidx.camera.core.AspectRatio
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.AspectRatioStrategy
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Gelişim fotoğrafı kamerası. Koç kamerasından ([EvenlyPoseCamera]) ayrıdır:
 * poz algılama ve iskelet yoktur, tek işi önizleme göstermek ve istenince bir
 * kare kaydetmektir.
 *
 * Fotoğraf, Dart'ın verdiği yola (yalnız cihazda kalan klasör, bkz.
 * device_only_store.dart) yazılır; galeriye eklenmez, hiçbir yere gönderilmez.
 * Kare yeniden sıkıştırıldığı için dosyada çekim bilgisi (EXIF) bulunmaz.
 *
 * Kanal: start{lens} → {front}, capture{path} → true, stop. iOS karşılığı:
 * ios/Runner/Evenly/EvenlyPhotoCamera.swift
 */
class EvenlyPhotoCamera(
    private val context: Context,
    private val lifecycleOwner: LifecycleOwner,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    companion object {
        private const val TAG = "EvenlyPhotoCamera"
        const val METHOD_CHANNEL = "com.breathflow.app/evenly_photo"
        /** Kaydedilen fotoğrafın yüksekliği; genişliği 3:4 oranındadır. */
        private const val HEIGHT = 1600
        private const val QUALITY = 88
    }

    private val main = Handler(Looper.getMainLooper())
    private var provider: ProcessCameraProvider? = null
    private var preview: Preview? = null
    private var capture: ImageCapture? = null
    private var host: PreviewView? = null
    private var writer: ExecutorService? = null
    private var shutter: MediaActionSound? = null
    /** Her start/stop'ta artar: beklerken durdurulan başlatma yarıda bırakılır. */
    private var generation = 0

    init {
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start((call.argument<String>("lens") ?: "front") == "front", result)
            "capture" -> {
                val path = call.argument<String>("path")
                if (path == null) result.error("NO_PATH", "path missing", null) else take(File(path), result)
            }
            "stop" -> {
                stop()
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    fun attach(view: PreviewView) {
        host = view
        preview?.setSurfaceProvider(view.surfaceProvider)
    }

    fun detach(view: PreviewView) {
        if (host !== view) return
        preview?.setSurfaceProvider(null)
        host = null
    }

    private fun start(front: Boolean, result: MethodChannel.Result) {
        stop()
        val g = generation
        val future = ProcessCameraProvider.getInstance(context)
        future.addListener({
            if (g != generation) {
                // Beklerken ekran kapandı: kamera bağlanmaz.
                result.error("STOPPED", "stopped while starting", null)
                return@addListener
            }
            try {
                val p = future.get()
                provider = p
                val ratio = AspectRatioStrategy(AspectRatio.RATIO_4_3, AspectRatioStrategy.FALLBACK_RULE_AUTO)
                val pv = Preview.Builder().setResolutionSelector(ResolutionSelector.Builder().setAspectRatioStrategy(ratio).build()).build()
                host?.let { pv.setSurfaceProvider(it.surfaceProvider) }
                val shot = ImageCapture.Builder()
                    .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
                    .setFlashMode(ImageCapture.FLASH_MODE_OFF)
                    .setResolutionSelector(
                        ResolutionSelector.Builder()
                            .setAspectRatioStrategy(ratio)
                            .setResolutionStrategy(
                                ResolutionStrategy(Size(HEIGHT, HEIGHT * 3 / 4), ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER)
                            ).build()
                    ).build()
                val wanted = if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA
                val other = if (front) CameraSelector.DEFAULT_BACK_CAMERA else CameraSelector.DEFAULT_FRONT_CAMERA
                val used = if (p.hasCamera(wanted)) wanted else other
                p.unbindAll()
                p.bindToLifecycle(lifecycleOwner, used, pv, shot)
                preview = pv
                capture = shot
                writer = Executors.newSingleThreadExecutor()
                shutter = MediaActionSound().apply { load(MediaActionSound.SHUTTER_CLICK) }
                result.success(mapOf("front" to (used == CameraSelector.DEFAULT_FRONT_CAMERA)))
            } catch (e: Exception) {
                Log.e(TAG, "start failed", e)
                stop()
                result.error("CAMERA_START", e.message, null)
            }
        }, ContextCompat.getMainExecutor(context))
    }

    private fun take(target: File, result: MethodChannel.Result) {
        val shot = capture
        val executor = writer
        if (shot == null || executor == null) {
            result.error("NOT_RUNNING", "camera not running", null)
            return
        }
        shot.takePicture(executor, object : ImageCapture.OnImageCapturedCallback() {
            override fun onCaptureSuccess(image: ImageProxy) {
                main.post { shutter?.play(MediaActionSound.SHUTTER_CLICK) }
                val error = try {
                    save(image, target)
                    null
                } catch (e: Throwable) {
                    Log.e(TAG, "save failed", e)
                    e
                } finally {
                    image.close()
                }
                main.post { if (error == null) result.success(true) else result.error("CAPTURE", error.message, null) }
            }

            override fun onError(e: ImageCaptureException) {
                Log.e(TAG, "capture failed", e)
                main.post { result.error("CAPTURE", e.message, null) }
            }
        })
    }

    /** Dik, aynasız, 3:4 ve en çok [HEIGHT] yüksekliğinde JPEG. Yarım dosya kalmaz. */
    private fun save(image: ImageProxy, target: File) {
        val raw = image.toBitmap()
        val turn = image.imageInfo.rotationDegrees
        val sideways = turn % 180 != 0
        // Ortadan 3:4 (dik) parça; kesim, döndürülmemiş karede yapılır.
        val w = if (sideways) raw.height else raw.width
        val h = if (sideways) raw.width else raw.height
        val cw = min(w, (h * 3f / 4f).roundToInt())
        val ch = min(h, (w * 4f / 3f).roundToInt())
        val rw = if (sideways) ch else cw
        val rh = if (sideways) cw else ch
        val scale = min(1f, HEIGHT.toFloat() / ch)
        val m = Matrix().apply {
            postScale(scale, scale)
            postRotate(turn.toFloat())
        }
        val out = Bitmap.createBitmap(raw, (raw.width - rw) / 2, (raw.height - rh) / 2, rw, rh, m, true)
        target.parentFile?.mkdirs()
        val tmp = File(target.path + ".tmp")
        FileOutputStream(tmp).use {
            check(out.compress(Bitmap.CompressFormat.JPEG, QUALITY, it)) { "jpeg failed" }
            it.fd.sync()
        }
        check(tmp.renameTo(target)) { "rename failed" }
    }

    fun stop() {
        generation++
        val used = listOfNotNull(preview, capture)
        try {
            if (used.isNotEmpty()) provider?.unbind(*used.toTypedArray())
        } catch (e: Exception) {
            Log.w(TAG, "unbind", e)
        }
        provider = null
        preview = null
        capture = null
        // Yazılmakta olan fotoğraf tamamlanır, yenisi alınmaz.
        writer?.shutdown()
        writer = null
        shutter?.release()
        shutter = null
    }
}

class EvenlyPhotoPreviewFactory(private val camera: EvenlyPhotoCamera) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView = EvenlyPhotoPreview(context, camera)

    companion object {
        const val VIEW_TYPE = "com.breathflow.app/evenly_photo_preview"
    }
}

/** Kırpılmayan önizleme: Flutter bu görünüme zaten 3:4 bir yer ayırır. */
class EvenlyPhotoPreview(context: Context, private val camera: EvenlyPhotoCamera) : PlatformView {
    private val view = PreviewView(context).apply {
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FILL_CENTER
    }

    init {
        camera.attach(view)
    }

    override fun getView(): View = view

    override fun dispose() = camera.detach(view)
}
