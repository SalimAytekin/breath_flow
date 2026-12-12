package com.breathflow.app.evenly

/**
 * Ekrandaki iskelet için eklem başına çizim durumu (iOS'taki SkeletonVisibility ile aynı).
 * - inFrameLikelihood ("noktanın görüntü içinde olma olasılığı") önce yumuşatılır, sonra
 *   histerezisle karar verilir: 0,5'te görünür olur, 0,3'ün altında kaybolur. Böylece
 *   eşik çevresinde yanıp sönmez (cihaz testi 2026-12-12).
 * - Görünür bir eklemden en çok iki kemik uzaktaki görünmez eklemler "tahmini" çizilir:
 *   ML Kit kadraj dışındaki noktanın konumunu da tahmin eder (yarısı görünen kolun devamı).
 * Yalnızca çizim içindir; Dart'a giden veri ham kalır.
 */
class SkeletonVisibility(private val count: Int, bones: List<Pair<Int, Int>>) {
    companion object {
        const val HIDDEN: Byte = 0
        const val ESTIMATED: Byte = 1
        const val SOLID: Byte = 2
        private const val SHOW_AT = 0.5f
        private const val HIDE_BELOW = 0.3f
        private const val SMOOTHING = 0.4f
        private const val MAX_ESTIMATED_STEPS = 2
    }

    private val neighbors: Array<MutableList<Int>> = Array(count) { mutableListOf() }
    private val level = FloatArray(count)
    private val solid = BooleanArray(count)
    private var fresh = true

    init {
        for ((a, b) in bones) {
            if (a < count && b < count) {
                neighbors[a].add(b)
                neighbors[b].add(a)
            }
        }
    }

    fun reset() {
        fresh = true
        level.fill(0f)
        solid.fill(false)
    }

    /** [likelihood]: 33 değer; dönen dizi eklem başına HIDDEN / ESTIMATED / SOLID. */
    fun update(likelihood: FloatArray): ByteArray {
        for (i in 0 until count) {
            val v = if (i < likelihood.size) likelihood[i] else 0f
            level[i] = if (fresh) v else level[i] + (v - level[i]) * SMOOTHING
            if (solid[i]) {
                if (level[i] < HIDE_BELOW) solid[i] = false
            } else if (level[i] >= SHOW_AT) {
                solid[i] = true
            }
        }
        fresh = false
        val states = ByteArray(count) { if (solid[it]) SOLID else HIDDEN }
        var frontier = (0 until count).filter { solid[it] }
        repeat(MAX_ESTIMATED_STEPS) {
            val next = mutableListOf<Int>()
            for (i in frontier) for (j in neighbors[i]) {
                if (states[j] == HIDDEN) {
                    states[j] = ESTIMATED
                    next.add(j)
                }
            }
            frontier = next
        }
        return states
    }
}
