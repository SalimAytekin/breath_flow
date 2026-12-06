package com.breathflow.app.evenly

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import androidx.camera.view.PreviewView
import com.breathflow.app.GraphicOverlay
import com.google.mlkit.vision.pose.Pose
import com.google.mlkit.vision.pose.PoseLandmark
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

/**
 * Kamera önizlemesi + iskelet çizimi, native görünüm olarak (Flutter PlatformView).
 *
 * ML Kit örnek uygulamasındaki (CameraXLivePreviewActivity) kanıtlanmış düzen kullanılır:
 * CameraX [PreviewView] görüntüyü cihaz yönüne göre kendisi döndürür ve ön kamerada aynalar;
 * [GraphicOverlay] (örnek uygulamadan, Apache 2.0) landmark'ları aynı ölçek/kırpma/ayna
 * dönüşümüyle çizer. Böylece önizleme ile iskelet her zaman aynı koordinat sistemindedir.
 *
 * Tekrar sayımı ve ipuçları burada DEĞİL, Dart motorundadır (landmark akışı ayrıca gider).
 */
class EvenlyPosePreviewFactory(private val camera: EvenlyPoseCamera) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        EvenlyPosePreview(context, camera)

    companion object {
        const val VIEW_TYPE = "com.breathflow.app/evenly_pose_preview"
    }
}

class EvenlyPosePreview(context: Context, private val camera: EvenlyPoseCamera) : PlatformView {
    private val root = FrameLayout(context)
    /** Analiz görüntüsünün en-boy oranında kutu: önizleme KIRPILMAZ, kullanıcı
     *  kameranın gördüğünün tamamını görür (cihaz testi 2026-12-06: tam ekran
     *  kırpma omuzları ekrandan taşırıyordu). */
    private val box = AspectBox(context)
    val previewView = PreviewView(context).apply {
        // TextureView tabanlı mod: Flutter platform görünümü içinde güvenilir.
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FILL_CENTER
    }
    val overlay = GraphicOverlay(context, null)

    init {
        val mp = ViewGroup.LayoutParams.MATCH_PARENT
        root.setBackgroundColor(Color.BLACK)
        box.addView(previewView, FrameLayout.LayoutParams(mp, mp))
        box.addView(overlay, FrameLayout.LayoutParams(mp, mp))
        root.addView(box, FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT, android.view.Gravity.CENTER))
        camera.attachPreview(this)
    }

    override fun getView(): View = root

    /** Dik analiz görüntüsünün boyutu (ör. 480×640). */
    fun setImageAspect(width: Int, height: Int) = box.setAspect(width, height)

    override fun dispose() {
        camera.detachPreview(this)
    }
}

/** Çocuklarını verilen en-boy oranında, ortalanmış en büyük kutuya yerleştirir. */
class AspectBox(context: Context) : FrameLayout(context) {
    private var aspect = 3f / 4f // genişlik / yükseklik

    fun setAspect(width: Int, height: Int) {
        if (width <= 0 || height <= 0) return
        val a = width.toFloat() / height
        if (kotlin.math.abs(a - aspect) < 0.001f) return
        aspect = a
        requestLayout()
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val w = MeasureSpec.getSize(widthMeasureSpec)
        val h = MeasureSpec.getSize(heightMeasureSpec)
        var bw = w
        var bh = (w / aspect).toInt()
        if (bh > h) {
            bh = h
            bw = (h * aspect).toInt()
        }
        super.onMeasure(
            MeasureSpec.makeMeasureSpec(bw, MeasureSpec.EXACTLY),
            MeasureSpec.makeMeasureSpec(bh, MeasureSpec.EXACTLY),
        )
    }
}

/**
 * Sade iskelet: gövde, kollar, bacaklar ve baş (kulak–göz–burun). Düşük güvenli
 * noktalar çizilmez — kullanıcı "görülmeyen" bölgeyi böylece anlar.
 */
class EvenlySkeletonGraphic(overlay: GraphicOverlay, private val pose: Pose) : GraphicOverlay.Graphic(overlay) {
    private val line = Paint().apply {
        color = Color.argb(230, 160, 190, 235)
        strokeWidth = 8f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        isAntiAlias = true
    }
    private val dot = Paint().apply {
        color = Color.WHITE
        style = Paint.Style.FILL
        isAntiAlias = true
    }

    override fun draw(canvas: Canvas) {
        for ((a, b) in BONES) {
            val p = pose.getPoseLandmark(a) ?: continue
            val q = pose.getPoseLandmark(b) ?: continue
            if (p.inFrameLikelihood < MIN_LIKELIHOOD || q.inFrameLikelihood < MIN_LIKELIHOOD) continue
            canvas.drawLine(
                translateX(p.position.x), translateY(p.position.y),
                translateX(q.position.x), translateY(q.position.y), line,
            )
        }
        for (lm in pose.allPoseLandmarks) {
            if (lm.landmarkType !in JOINTS || lm.inFrameLikelihood < MIN_LIKELIHOOD) continue
            canvas.drawCircle(translateX(lm.position.x), translateY(lm.position.y), 10f, dot)
        }
    }

    companion object {
        const val MIN_LIKELIHOOD = 0.5f
        private val BONES = listOf(
            PoseLandmark.LEFT_EAR to PoseLandmark.LEFT_EYE,
            PoseLandmark.LEFT_EYE to PoseLandmark.NOSE,
            PoseLandmark.NOSE to PoseLandmark.RIGHT_EYE,
            PoseLandmark.RIGHT_EYE to PoseLandmark.RIGHT_EAR,
            PoseLandmark.LEFT_SHOULDER to PoseLandmark.RIGHT_SHOULDER,
            PoseLandmark.LEFT_SHOULDER to PoseLandmark.LEFT_ELBOW,
            PoseLandmark.LEFT_ELBOW to PoseLandmark.LEFT_WRIST,
            PoseLandmark.RIGHT_SHOULDER to PoseLandmark.RIGHT_ELBOW,
            PoseLandmark.RIGHT_ELBOW to PoseLandmark.RIGHT_WRIST,
            PoseLandmark.LEFT_SHOULDER to PoseLandmark.LEFT_HIP,
            PoseLandmark.RIGHT_SHOULDER to PoseLandmark.RIGHT_HIP,
            PoseLandmark.LEFT_HIP to PoseLandmark.RIGHT_HIP,
            PoseLandmark.LEFT_HIP to PoseLandmark.LEFT_KNEE,
            PoseLandmark.LEFT_KNEE to PoseLandmark.LEFT_ANKLE,
            PoseLandmark.RIGHT_HIP to PoseLandmark.RIGHT_KNEE,
            PoseLandmark.RIGHT_KNEE to PoseLandmark.RIGHT_ANKLE,
        )
        private val JOINTS = setOf(
            PoseLandmark.NOSE, PoseLandmark.LEFT_EAR, PoseLandmark.RIGHT_EAR,
            PoseLandmark.LEFT_SHOULDER, PoseLandmark.RIGHT_SHOULDER,
            PoseLandmark.LEFT_ELBOW, PoseLandmark.RIGHT_ELBOW,
            PoseLandmark.LEFT_WRIST, PoseLandmark.RIGHT_WRIST,
            PoseLandmark.LEFT_HIP, PoseLandmark.RIGHT_HIP,
            PoseLandmark.LEFT_KNEE, PoseLandmark.RIGHT_KNEE,
            PoseLandmark.LEFT_ANKLE, PoseLandmark.RIGHT_ANKLE,
        )
    }
}
