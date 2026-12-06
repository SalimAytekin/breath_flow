package com.breathflow.app.evenly

import android.annotation.SuppressLint
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.util.Size
import android.view.Surface
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.pose.Pose
import com.google.mlkit.vision.pose.PoseDetection
import com.google.mlkit.vision.pose.PoseDetector
import com.google.mlkit.vision.pose.PoseLandmark
import com.google.mlkit.vision.pose.accurate.AccuratePoseDetectorOptions
import com.google.mlkit.vision.pose.defaults.PoseDetectorOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Evenly AI koçu için native kamera + poz algılama.
 *
 * Mimari:
 *  - Kamera önizlemesi CameraX Preview → Flutter Texture (GPU, kare kopyalanmaz).
 *  - Analiz CameraX ImageAnalysis (KEEP_ONLY_LATEST) → ML Kit Pose (akış modu).
 *  - Flutter'a yalnızca landmark'lar gider: kare başına tek DoubleArray
 *    (6 + 33*4 = 138 sayı ≈ 1.1 KB). Değerlendirme mantığı Dart motorundadır,
 *    böylece Android ve iOS aynı kuralları kullanır.
 *
 * Veri sözleşmesi (v1) Dart tarafındaki PoseFrame.decode ile aynıdır:
 *  [version, timestampMs, imageWidth, imageHeight, flags(bit0=ön kamera), poseFound,
 *   x0, y0, z0, v0, ..., x32, y32, z32, v32]
 * x,y dik (rotasyonu düzeltilmiş) analiz görüntüsünde piksel cinsindendir,
 * AYNALANMAMIŞTIR. Sol/sağ landmark adları anatomiktir.
 *
 * Görüntüler cihazdan çıkmaz ve kaydedilmez.
 *
 * NOT: Bu sınıf derlenmektedir ancak gerçek cihazda henüz test EDİLMEDİ
 * (önizleme yönü, ayna, FPS ve gecikme ölçülmeli; bkz. docs/coach/ARCHITECTURE.md).
 */
class EvenlyPoseCamera(
    private val activity: android.app.Activity,
    private val lifecycleOwner: LifecycleOwner,
    messenger: BinaryMessenger,
    private val textures: TextureRegistry,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val TAG = "EvenlyPoseCamera"
        const val METHOD_CHANNEL = "com.breathflow.app/evenly_pose"
        const val EVENT_CHANNEL = "com.breathflow.app/evenly_pose_frames"
        const val PROTOCOL_VERSION = 1.0
        const val LANDMARKS = 33
        const val HEADER = 6
    }

    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var provider: ProcessCameraProvider? = null
    private var detector: PoseDetector? = null
    private var analysisExecutor: ExecutorService? = null
    private var textureEntry: TextureRegistry.SurfaceTextureEntry? = null
    private var previewSurface: Surface? = null
    private val running = AtomicBoolean(false)
    private val busy = AtomicBoolean(false)
    private var frontCamera = true

    // basit ölçümler (Dart'a durum olarak gönderilir; doğrulanmış değer değildir)
    private var framesProcessed = 0L
    private var lastStatsMs = 0L
    private var inferenceSumMs = 0L

    init {
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(this)
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                val front = (call.argument<String>("lens") ?: "front") == "front"
                val accurate = call.argument<Boolean>("accurate") ?: false
                start(front, accurate, result)
            }
            "stop" -> {
                stop()
                result.success(true)
            }
            "isSupported" -> result.success(true)
            else -> result.notImplemented()
        }
    }

    @SuppressLint("UnsafeOptInUsageError")
    private fun start(front: Boolean, accurate: Boolean, result: MethodChannel.Result) {
        if (running.get()) stop()
        frontCamera = front
        val future = ProcessCameraProvider.getInstance(activity)
        future.addListener({
            try {
                val p = future.get()
                provider = p
                detector = if (accurate) {
                    PoseDetection.getClient(
                        AccuratePoseDetectorOptions.Builder()
                            .setDetectorMode(AccuratePoseDetectorOptions.STREAM_MODE)
                            .build()
                    )
                } else {
                    PoseDetection.getClient(
                        PoseDetectorOptions.Builder()
                            .setDetectorMode(PoseDetectorOptions.STREAM_MODE)
                            .build()
                    )
                }
                analysisExecutor = Executors.newSingleThreadExecutor()

                val entry = textures.createSurfaceTexture()
                textureEntry = entry

                val selector = ResolutionSelector.Builder()
                    .setResolutionStrategy(
                        ResolutionStrategy(Size(480, 640), ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER)
                    ).build()

                val preview = Preview.Builder().setResolutionSelector(selector).build()
                var previewInfo: Map<String, Any>? = null
                var rotation = 0
                preview.setSurfaceProvider(ContextCompat.getMainExecutor(activity)) { request ->
                    val res = request.resolution
                    entry.surfaceTexture().setDefaultBufferSize(res.width, res.height)
                    val surface = Surface(entry.surfaceTexture())
                    previewSurface = surface
                    request.setTransformationInfoListener(ContextCompat.getMainExecutor(activity)) { info ->
                        rotation = info.rotationDegrees
                        sendStatus(mapOf("type" to "transform", "rotation" to info.rotationDegrees))
                    }
                    request.provideSurface(surface, ContextCompat.getMainExecutor(activity)) {
                        surface.release()
                    }
                    previewInfo = mapOf("width" to res.width, "height" to res.height)
                    sendStatus(mapOf("type" to "preview", "width" to res.width, "height" to res.height, "rotation" to rotation))
                }

                val analysis = ImageAnalysis.Builder()
                    .setResolutionSelector(selector)
                    .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                    .setOutputImageFormat(ImageAnalysis.OUTPUT_IMAGE_FORMAT_YUV_420_888)
                    .build()
                analysis.setAnalyzer(analysisExecutor!!) { proxy -> analyze(proxy) }

                val cameraSelector = if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA
                p.unbindAll()
                p.bindToLifecycle(lifecycleOwner, cameraSelector, preview, analysis)
                running.set(true)
                framesProcessed = 0
                lastStatsMs = SystemClock.elapsedRealtime()
                inferenceSumMs = 0
                result.success(mapOf("textureId" to entry.id(), "front" to front))
                if (previewInfo != null) Log.d(TAG, "preview $previewInfo")
            } catch (e: Exception) {
                Log.e(TAG, "start failed", e)
                stop()
                result.error("CAMERA_START", e.message, null)
            }
        }, ContextCompat.getMainExecutor(activity))
    }

    @SuppressLint("UnsafeOptInUsageError")
    private fun analyze(proxy: ImageProxy) {
        val media = proxy.image
        val det = detector
        if (media == null || det == null || !running.get() || !busy.compareAndSet(false, true)) {
            proxy.close()
            return
        }
        val rot = proxy.imageInfo.rotationDegrees
        val upright = rot == 90 || rot == 270
        val w = if (upright) proxy.height else proxy.width
        val h = if (upright) proxy.width else proxy.height
        // Kamera zaman damgası (ns) → ms. Monoton ve kareye bağlı.
        val tMs = proxy.imageInfo.timestamp / 1_000_000L
        val started = SystemClock.elapsedRealtime()
        val input = InputImage.fromMediaImage(media, rot)
        det.process(input)
            .addOnSuccessListener { pose -> emit(pack(pose, tMs, w, h)) }
            .addOnFailureListener { e -> Log.w(TAG, "pose failed", e) }
            .addOnCompleteListener {
                inferenceSumMs += SystemClock.elapsedRealtime() - started
                framesProcessed++
                busy.set(false)
                proxy.close()
                maybeSendStats()
            }
    }

    private fun pack(pose: Pose, tMs: Long, w: Int, h: Int): DoubleArray {
        val all = pose.allPoseLandmarks
        val out = DoubleArray(HEADER + LANDMARKS * 4)
        out[0] = PROTOCOL_VERSION
        out[1] = tMs.toDouble()
        out[2] = w.toDouble()
        out[3] = h.toDouble()
        out[4] = if (frontCamera) 1.0 else 0.0
        out[5] = if (all.isEmpty()) 0.0 else 1.0
        if (all.isEmpty()) return out.copyOf(HEADER)
        for (lm in all) {
            val i = lm.landmarkType
            if (i < 0 || i >= LANDMARKS) continue
            val o = HEADER + i * 4
            val p = lm.position3D
            out[o] = p.x.toDouble()
            out[o + 1] = p.y.toDouble()
            out[o + 2] = p.z.toDouble()
            out[o + 3] = lm.inFrameLikelihood.toDouble()
        }
        return out
    }

    private fun emit(data: DoubleArray) {
        main.post { sink?.success(data) }
    }

    private fun sendStatus(map: Map<String, Any>) {
        main.post { sink?.success(map) }
    }

    private fun maybeSendStats() {
        val now = SystemClock.elapsedRealtime()
        val dt = now - lastStatsMs
        if (dt < 2000 || framesProcessed == 0L) return
        val fps = framesProcessed * 1000.0 / dt
        val inf = inferenceSumMs.toDouble() / framesProcessed
        framesProcessed = 0
        inferenceSumMs = 0
        lastStatsMs = now
        Log.d(TAG, "stats fps=%.1f inferenceMs=%.1f".format(fps, inf))
        sendStatus(mapOf("type" to "stats", "fps" to fps, "inferenceMs" to inf))
    }

    fun stop() {
        running.set(false)
        try {
            provider?.unbindAll()
        } catch (e: Exception) {
            Log.w(TAG, "unbind", e)
        }
        provider = null
        try {
            detector?.close()
        } catch (_: Exception) {
        }
        detector = null
        analysisExecutor?.shutdown()
        analysisExecutor = null
        previewSurface?.release()
        previewSurface = null
        textureEntry?.release()
        textureEntry = null
        busy.set(false)
    }

    fun dispose() {
        stop()
        sink = null
    }

    @Suppress("unused")
    private fun landmarkName(type: Int): String = when (type) {
        PoseLandmark.NOSE -> "nose"
        else -> type.toString()
    }
}
