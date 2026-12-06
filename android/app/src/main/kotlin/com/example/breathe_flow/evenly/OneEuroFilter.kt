package com.breathflow.app.evenly

import kotlin.math.PI
import kotlin.math.abs

/**
 * One Euro filtresi (Casiez, Roussel, Vogel; CHI 2012): hareket yavaşken güçlü
 * yumuşatır (titreme bastırılır), hızlandıkça kesim frekansı yükselir (gecikme azalır).
 * Yalnızca ekrandaki iskelet çizimi için kullanılır; sayım motoru Dart'ta kendi
 * filtresini uygular.
 */
class OneEuroFilter(
    // Cihaz testi 2026-12-06: 1.0 Hz ile hafif titreme kaldı; durgunken daha güçlü yumuşatma.
    private val minCutoff: Double = 0.5,
    private val beta: Double = 0.03,
    private val dCutoff: Double = 1.0,
) {
    private var xPrev = 0.0
    private var dxPrev = 0.0
    private var tPrev = -1.0

    private fun alpha(cutoff: Double, dt: Double): Double {
        val tau = 1.0 / (2 * PI * cutoff)
        return 1.0 / (1.0 + tau / dt)
    }

    fun filter(x: Double, tSec: Double): Double {
        if (tPrev < 0) {
            xPrev = x; dxPrev = 0.0; tPrev = tSec
            return x
        }
        val dt = (tSec - tPrev).coerceIn(1e-3, 0.5)
        tPrev = tSec
        val dx = (x - xPrev) / dt
        val aD = alpha(dCutoff, dt)
        val dxHat = aD * dx + (1 - aD) * dxPrev
        val cutoff = minCutoff + beta * abs(dxHat)
        val a = alpha(cutoff, dt)
        val xHat = a * x + (1 - a) * xPrev
        xPrev = xHat
        dxPrev = dxHat
        return xHat
    }
}

/** 33 landmark × (x, y) için filtre takımı. */
class LandmarkSmoother(private val count: Int = 33) {
    private var fx = Array(count) { OneEuroFilter() }
    private var fy = Array(count) { OneEuroFilter() }

    fun reset() {
        fx = Array(count) { OneEuroFilter() }
        fy = Array(count) { OneEuroFilter() }
    }

    fun x(i: Int, v: Float, tSec: Double) = fx[i].filter(v.toDouble(), tSec).toFloat()
    fun y(i: Int, v: Float, tSec: Double) = fy[i].filter(v.toDouble(), tSec).toFloat()
}
