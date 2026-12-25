package com.breathflow.app.evenly

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.os.ParcelFileDescriptor
import androidx.camera.core.ImageProxy
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.core.Delegate
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.poselandmarker.PoseLandmarker
import java.io.File

/**
 * MediaPipe Pose Landmarker (deneysel, yalnız geliştirici menüsünden seçilir).
 *
 * ML Kit ile aynı 33 nokta ve aynı sıra (BlazePose). Model dosyasını Dart tarafı
 * indirir (PoseModelStore) ve yolunu verir. Video kipi: kareler sırayla işlenir ve
 * kişi kareler arasında takip edilir.
 *
 * Tek iş parçacığında kullanılır (analiz); [close] da aynı iş parçacığında çağrılır.
 */
class MediaPipePose(context: Context, model: File) {
    private val landmarker: PoseLandmarker =
        ParcelFileDescriptor.open(model, ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
            PoseLandmarker.createFromOptions(
                context,
                PoseLandmarker.PoseLandmarkerOptions.builder()
                    // Yalnız CPU: ML Kit'te GPU seçimi Samsung A26'da yerel olarak çökmüştü.
                    .setBaseOptions(BaseOptions.builder().setModelAssetFileDescriptor(fd.fd).setDelegate(Delegate.CPU).build())
                    .setRunningMode(RunningMode.VIDEO)
                    .setNumPoses(1)
                    .build()
            )
        }
    private var lastMs = -1L

    /**
     * Dik ve aynasız görüntüdeki pikseller: 33 × (x, y, z, v); kimse yoksa null.
     *
     * `v` için MediaPipe'ın "visibility" değeri DEĞİL "presence" değeri kullanılır:
     * visibility vücudun arkasında kalan kol ve dizde 0,1'e düşer, motorun beklediği
     * ML Kit inFrameLikelihood ise "nokta kadrajda mı" demektir ve presence ona karşılık gelir.
     */
    fun detect(proxy: ImageProxy, tMs: Long, w: Int, h: Int): DoubleArray? {
        // Zaman damgası her karede artmalı; aksi hâlde MediaPipe hata verir.
        val t = if (tMs > lastMs) tMs else lastMs + 1
        lastMs = t
        val image = BitmapImageBuilder(upright(proxy)).build()
        val pose = landmarker.detectForVideo(image, t).landmarks().firstOrNull() ?: return null
        if (pose.size < EvenlyPoseCamera.LANDMARKS) return null
        val out = DoubleArray(EvenlyPoseCamera.LANDMARKS * 4)
        for (i in 0 until EvenlyPoseCamera.LANDMARKS) {
            val lm = pose[i]
            out[i * 4] = lm.x().toDouble() * w
            out[i * 4 + 1] = lm.y().toDouble() * h
            out[i * 4 + 2] = lm.z().toDouble() * w
            out[i * 4 + 3] = lm.presence().orElse(lm.visibility().orElse(0f)).toDouble()
        }
        return out
    }

    private fun upright(proxy: ImageProxy): Bitmap {
        val bmp = proxy.toBitmap()
        val rot = proxy.imageInfo.rotationDegrees
        if (rot == 0) return bmp
        return Bitmap.createBitmap(bmp, 0, 0, bmp.width, bmp.height, Matrix().apply { postRotate(rot.toFloat()) }, true)
    }

    fun close() = landmarker.close()
}
