package com.breathflow.app.evenly

import android.annotation.SuppressLint
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.util.Size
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
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Evenly AI koçu için native kamera + poz algılama.
 *
 * Mimari:
 *  - Kamera önizlemesi ve iskelet native görünümdedir ([EvenlyPosePreview]: CameraX
 *    PreviewView + ML Kit örneğindeki GraphicOverlay). Yön/ayna/kırpma orada çözülür.
 *  - Analiz CameraX ImageAnalysis (KEEP_ONLY_LATEST) → ML Kit Pose (akış modu) ya da
 *    geliştirici menüsünden seçildiyse MediaPipe ([MediaPipePose]).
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
 * Cihaz testi (2026-12-06, Samsung A26): ilk sürümde Flutter Texture + Dart'ta döndürme
 * kullanılıyordu ve önizleme 90° yan dönüyordu; bu yüzden örnek uygulamanın düzenine geçildi.
 */
class EvenlyPoseCamera(
    private val activity: android.app.Activity,
    private val lifecycleOwner: LifecycleOwner,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val TAG = "EvenlyPoseCamera"
        const val METHOD_CHANNEL = "com.breathflow.app/evenly_pose"
        const val EVENT_CHANNEL = "com.breathflow.app/evenly_pose_frames"
        const val PROTOCOL_VERSION = 1.0
        const val LANDMARKS = 33
        const val HEADER = 6
        private const val HOLD_AFTER_LOSS_MS = 400L
    }

    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var provider: ProcessCameraProvider? = null
    private var detector: PoseDetector? = null
    /** Seçiliyse ML Kit yerine bu çalışır. */
    private var mediaPipe: MediaPipePose? = null
    /** Her start/stop'ta artar: model açılırken durdurulan başlatma yarıda bırakılır. */
    private var generation = 0
    private var analysisExecutor: ExecutorService? = null
    private var previewHost: EvenlyPosePreview? = null
    private var previewUseCase: Preview? = null
    private val running = AtomicBoolean(false)
    private val busy = AtomicBoolean(false)
    private var frontCamera = true
    private val smoother = LandmarkSmoother(LANDMARKS)
    private val visibility = SkeletonVisibility(LANDMARKS, EvenlySkeletonGraphic.BONES)
    /** Son pozun bulunduğu an (ms, kamera saati); -1 = yok. Kısa kayıplarda iskelet silinmez. */
    private var lastPoseMs = -1L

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
                val model = call.argument<String>("mediapipe")
                if (model == null) start(front, accurate, result) else startMediaPipe(front, File(model), result)
            }
            "stop" -> {
                stop()
                result.success(true)
            }
            "isSupported" -> result.success(true)
            else -> result.notImplemented()
        }
    }

    /** Native önizleme görünümü oluşturulunca çağrılır (PlatformView). */
    fun attachPreview(host: EvenlyPosePreview) {
        previewHost = host
        previewUseCase?.setSurfaceProvider(host.previewView.surfaceProvider)
    }

    fun detachPreview(host: EvenlyPosePreview) {
        if (previewHost !== host) return
        previewUseCase?.setSurfaceProvider(null)
        previewHost = null
    }

    /** Model açılması yarım saniyeyi bulabilir: arka planda açılır. Açılamazsa ML Kit Base ile sürer. */
    private fun startMediaPipe(front: Boolean, model: File, result: MethodChannel.Result) {
        stop()
        val g = generation
        val executor = Executors.newSingleThreadExecutor()
        executor.execute {
            val mp = try {
                MediaPipePose(activity.applicationContext, model)
            } catch (e: Throwable) {
                Log.e(TAG, "mediapipe open failed", e)
                null
            }
            main.post {
                if (g != generation) {
                    // Model açılırken ekran kapandı: kamera hiç açılmaz.
                    executor.execute { mp?.close() }
                    executor.shutdown()
                    result.success(mapOf("textureId" to 0, "front" to front, "accurate" to false, "mediapipe" to (mp != null)))
                } else if (mp == null) {
                    executor.shutdown()
                    start(front, false, result)
                } else {
                    start(front, false, result, mp, executor)
                }
            }
        }
    }

    @SuppressLint("UnsafeOptInUsageError")
    private fun start(
        front: Boolean,
        accurate: Boolean,
        result: MethodChannel.Result,
        mp: MediaPipePose? = null,
        executor: ExecutorService? = null,
    ) {
        if (running.get() || mediaPipe != null) stop()
        val g = ++generation
        mediaPipe = mp
        analysisExecutor = executor
        frontCamera = front
        val future = ProcessCameraProvider.getInstance(activity)
        future.addListener({
            if (g != generation) {
                // Beklerken durduruldu: kamera bağlanmaz.
                result.success(mapOf("textureId" to 0, "front" to front, "accurate" to accurate, "mediapipe" to (mp != null)))
                return@addListener
            }
            try {
                val p = future.get()
                provider = p
                detector = if (mp != null) {
                    null
                } else if (accurate) {
                    PoseDetection.getClient(
                        AccuratePoseDetectorOptions.Builder()
                            .setDetectorMode(AccuratePoseDetectorOptions.STREAM_MODE)
                            // Yalnız CPU: GPU seçimi için ML Kit ayrı bir 'mini_benchmark' süreci başlatıyor;
                            // bu süreç Android 17 / Samsung A26'da yerel olarak çöktü (cihaz testi 2026-12-06).
                            .setPreferredHardwareConfigs(AccuratePoseDetectorOptions.CPU)
                            .build()
                    )
                } else {
                    PoseDetection.getClient(
                        PoseDetectorOptions.Builder()
                            .setDetectorMode(PoseDetectorOptions.STREAM_MODE)
                            // Yalnız CPU: GPU seçimi için ML Kit ayrı bir 'mini_benchmark' süreci başlatıyor;
                            // bu süreç Android 17 / Samsung A26'da yerel olarak çöktü (cihaz testi 2026-12-06).
                            .setPreferredHardwareConfigs(PoseDetectorOptions.CPU)
                            .build()
                    )
                }
                if (analysisExecutor == null) analysisExecutor = Executors.newSingleThreadExecutor()

                val host = previewHost
                if (host == null) {
                    result.error("NO_PREVIEW", "preview view not attached", null)
                    return@addListener
                }
                val selector = ResolutionSelector.Builder()
                    .setResolutionStrategy(
                        ResolutionStrategy(Size(480, 640), ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER)
                    ).build()

                val preview = Preview.Builder().setResolutionSelector(selector).build()
                preview.setSurfaceProvider(host.previewView.surfaceProvider)
                previewUseCase = preview
                host.overlay.clear()
                smoother.reset()
                visibility.reset()
                lastPoseMs = -1L

                val analysis = ImageAnalysis.Builder()
                    .setResolutionSelector(selector)
                    .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                    .setOutputImageFormat(
                        if (mp != null) ImageAnalysis.OUTPUT_IMAGE_FORMAT_RGBA_8888 else ImageAnalysis.OUTPUT_IMAGE_FORMAT_YUV_420_888
                    )
                    .build()
                analysis.setAnalyzer(analysisExecutor!!) { proxy -> analyze(proxy) }

                // İstenen kamera yoksa (ön kamerası olmayan tablet, emülatör) diğerine,
                // o da yoksa bulunan ilk kameraya geçilir.
                fun has(sel: CameraSelector) = try { p.hasCamera(sel) } catch (_: Exception) { false }
                val wanted = if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA
                val other = if (front) CameraSelector.DEFAULT_BACK_CAMERA else CameraSelector.DEFAULT_FRONT_CAMERA
                val usedFront: Boolean
                val cameraSelector = when {
                    has(wanted) -> { usedFront = front; wanted }
                    has(other) -> { usedFront = !front; other }
                    else -> {
                        val info = p.availableCameraInfos.firstOrNull() ?: throw IllegalStateException("no camera")
                        usedFront = info.lensFacing == CameraSelector.LENS_FACING_FRONT
                        info.cameraSelector
                    }
                }
                frontCamera = usedFront
                p.unbindAll()
                p.bindToLifecycle(lifecycleOwner, cameraSelector, preview, analysis)
                running.set(true)
                framesProcessed = 0
                lastStatsMs = SystemClock.elapsedRealtime()
                inferenceSumMs = 0
                // textureId sözleşmesi korunur (0 = native görünüm); Dart yalnız "başladı" olarak kullanır.
                result.success(mapOf("textureId" to 0, "front" to usedFront, "accurate" to accurate, "mediapipe" to (mp != null)))
            } catch (e: Exception) {
                Log.e(TAG, "start failed", e)
                stop()
                result.error("CAMERA_START", e.message, null)
            }
        }, ContextCompat.getMainExecutor(activity))
    }

    @SuppressLint("UnsafeOptInUsageError")
    private fun analyze(proxy: ImageProxy) {
        val mp = mediaPipe
        if (mp != null) {
            analyzeMediaPipe(mp, proxy)
            return
        }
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
            .addOnSuccessListener { pose ->
                val data = pack(pose, tMs, w, h)
                emit(data)
                draw(data, tMs, w, h)
            }
            .addOnFailureListener { e -> Log.w(TAG, "pose failed", e) }
            .addOnCompleteListener {
                inferenceSumMs += SystemClock.elapsedRealtime() - started
                framesProcessed++
                busy.set(false)
                proxy.close()
                maybeSendStats()
            }
    }

    /** MediaPipe eşzamanlı çalışır: kare burada işlenir, bitince bırakılır. */
    private fun analyzeMediaPipe(mp: MediaPipePose, proxy: ImageProxy) {
        try {
            if (!running.get()) return
            val rot = proxy.imageInfo.rotationDegrees
            val upright = rot == 90 || rot == 270
            val w = if (upright) proxy.height else proxy.width
            val h = if (upright) proxy.width else proxy.height
            val tMs = proxy.imageInfo.timestamp / 1_000_000L
            val started = SystemClock.elapsedRealtime()
            val pose = mp.detect(proxy, tMs, w, h)
            inferenceSumMs += SystemClock.elapsedRealtime() - started
            framesProcessed++
            val data = header(tMs, w, h, pose != null)
            val out = if (pose == null) data else data + pose
            emit(out)
            draw(out, tMs, w, h)
            maybeSendStats()
        } catch (e: Exception) {
            Log.w(TAG, "mediapipe failed", e)
        } finally {
            proxy.close()
        }
    }

    private fun header(tMs: Long, w: Int, h: Int, found: Boolean) = doubleArrayOf(
        PROTOCOL_VERSION, tMs.toDouble(), w.toDouble(), h.toDouble(), if (frontCamera) 1.0 else 0.0, if (found) 1.0 else 0.0,
    )

    private fun pack(pose: Pose, tMs: Long, w: Int, h: Int): DoubleArray {
        val all = pose.allPoseLandmarks
        val head = header(tMs, w, h, all.isNotEmpty())
        if (all.isEmpty()) return head
        val out = head.copyOf(HEADER + LANDMARKS * 4)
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

    /** Örnek uygulamadaki gibi: dik görüntü boyutu + ön kamerada ayna → GraphicOverlay. */
    private fun draw(data: DoubleArray, tMs: Long, w: Int, h: Int) {
        val front = frontCamera
        if (data.size <= HEADER) {
            // Tek tük boş karede iskelet hemen silinmez (iOS ile aynı: 400 ms).
            if (lastPoseMs >= 0 && tMs - lastPoseMs < HOLD_AFTER_LOSS_MS) return
            if (lastPoseMs >= 0) {
                lastPoseMs = -1L
                smoother.reset()
                visibility.reset()
                main.post { previewHost?.overlay?.let { it.clear(); it.postInvalidate() } }
            }
            return
        }
        lastPoseMs = tMs
        // Ekrandaki iskelet için One Euro yumuşatma (analiz iş parçacığında, sırayla).
        val pts = FloatArray(LANDMARKS * 3)
        val likelihood = FloatArray(LANDMARKS)
        val tSec = tMs / 1000.0
        for (i in 0 until LANDMARKS) {
            val o = HEADER + i * 4
            pts[i * 3] = smoother.x(i, data[o].toFloat(), tSec)
            pts[i * 3 + 1] = smoother.y(i, data[o + 1].toFloat(), tSec)
            pts[i * 3 + 2] = data[o + 3].toFloat()
            likelihood[i] = data[o + 3].toFloat()
        }
        val states = visibility.update(likelihood)
        main.post {
            val host = previewHost ?: return@post
            val overlay = host.overlay
            if (!running.get()) return@post
            host.setImageAspect(w, h)
            overlay.setImageSourceInfo(w, h, front)
            overlay.clear()
            overlay.add(EvenlySkeletonGraphic(overlay, pts, states))
            overlay.postInvalidate()
        }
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
        generation++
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
        // MediaPipe, kare işleyen iş parçacığında kapanır: işlenen kare yarıda kalmaz.
        mediaPipe?.let { mp ->
            analysisExecutor?.execute {
                try {
                    mp.close()
                } catch (e: Exception) {
                    Log.w(TAG, "mediapipe close", e)
                }
            }
        }
        mediaPipe = null
        analysisExecutor?.shutdown()
        analysisExecutor = null
        previewUseCase = null
        previewHost?.overlay?.let { it.clear(); it.postInvalidate() }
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
