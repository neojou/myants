package com.neojou.myants.render3d.actors

import java.io.File
import java.io.FileNotFoundException
import kotlin.math.abs
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** #148: queen and brood glbs parse, meet the Artist asset contract, and fall back one by one. */
class QueenBroodGlbFallbackTest {
    private val assets: Map<String, String> = linkedMapOf(
        "queen" to "ants/queen.glb",
        "egg" to "brood/egg.glb",
        "larva" to "brood/larva.glb",
        "pupa" to "brood/pupa.glb",
    )

    private fun bytes(path: String): ByteArray =
        listOf(File("assets/models/$path"), File("koolApp/assets/models/$path")).first { it.isFile }.readBytes()

    private fun run(label: String, loaded: Result<ByteArray>): Pair<AntMesh?, List<String>> {
        val warnings = mutableListOf<String>()
        val model = parseGlbOrFallback(label, "flattened spheres", loaded, { warnings += it }, ::parseGltfMerged)
        return model to warnings
    }

    private class Box(mesh: AntMesh) {
        val min = FloatArray(3) { Float.POSITIVE_INFINITY }
        val max = FloatArray(3) { Float.NEGATIVE_INFINITY }
        val tris = mesh.indices.size / 3
        val positions = mesh.positions

        init {
            var i = 0
            while (i < mesh.positions.size) {
                for (k in 0 until 3) {
                    min[k] = minOf(min[k], mesh.positions[i + k])
                    max[k] = maxOf(max[k], mesh.positions[i + k])
                }
                i += 3
            }
        }

        fun size(k: Int) = max[k] - min[k]
        fun centre(k: Int) = (max[k] + min[k]) * 0.5f
    }

    @Test
    fun intactFilesParseWithoutWarnings() {
        for ((label, path) in assets) {
            val (model, warnings) = run(label, Result.success(bytes(path)))
            assertNotNull(model, label)
            assertTrue(warnings.isEmpty(), "$label $warnings")
        }
    }

    @Test
    fun missingFileFallsBackWithOneWarning() {
        for (label in assets.keys) {
            val (model, warnings) = run(label, Result.failure(FileNotFoundException("no such asset")))
            assertNull(model, label)
            assertEquals(1, warnings.size, label)
            assertTrue("missing" in warnings[0] && label in warnings[0] && "flattened spheres" in warnings[0], warnings[0])
        }
    }

    @Test
    fun corruptHeaderFallsBackWithOneWarning() {
        for ((label, path) in assets) {
            val corrupt = bytes(path).copyOf().also { for (i in 0 until 4) it[i] = 0 }
            val (model, warnings) = run(label, Result.success(corrupt))
            assertNull(model, label)
            assertEquals(1, warnings.size, label)
            assertTrue("failed" in warnings[0] && label in warnings[0], warnings[0])
        }
    }

    @Test
    fun truncatedFileFallsBackWithOneWarning() {
        for ((label, path) in assets) {
            val full = bytes(path)
            for (cut in listOf(0, 11, 20, full.size / 2, full.size - 1)) {
                val (model, warnings) = run(label, Result.success(full.copyOf(cut)))
                assertNull(model, "$label cut $cut")
                assertEquals(1, warnings.size, "$label cut $cut")
            }
        }
    }

    @Test
    fun oneBrokenAssetDoesNotAffectTheOtherThree() {
        for (broken in assets.keys) {
            for ((label, path) in assets) {
                val loaded = if (label == broken) {
                    Result.success(bytes(path).copyOf().also { for (i in 0 until 4) it[i] = 0 })
                } else {
                    Result.success(bytes(path))
                }
                val (model, warnings) = run(label, loaded)
                if (label == broken) {
                    assertNull(model, "$label broken")
                    assertEquals(1, warnings.size, "$label broken")
                } else {
                    assertNotNull(model, "$label while $broken broken")
                    assertTrue(warnings.isEmpty(), "$label $warnings")
                }
            }
        }
    }

    @Test
    fun queenBoundingBoxMatchesTheSpec() {
        val box = Box(parseGltfMerged(bytes("ants/queen.glb")))
        assertTrue(abs(box.size(0) - 1f) < 1e-3f, "length " + box.size(0))
        assertTrue(abs(box.min[0] - (-19f / 34f)) < 1e-3f, "min x " + box.min[0])
        assertTrue(abs(box.max[0] - (15f / 34f)) < 1e-3f, "max x " + box.max[0])
        assertTrue(abs(box.min[1] - (-7f / 34f)) < 1e-3f, "min y " + box.min[1])
        assertTrue(abs(box.max[1] - (7f / 34f)) < 1e-3f, "max y " + box.max[1])
        assertTrue(abs(box.centre(2)) < 1e-3f, "z centre " + box.centre(2))
        var headTop = 0f
        var gasterTop = 0f
        var i = 0
        val p = box.positions
        while (i < p.size) {
            if (p[i] > box.max[0] - 0.2f) headTop = maxOf(headTop, p[i + 1])
            if (p[i] < box.min[0] + 0.33f) gasterTop = maxOf(gasterTop, p[i + 1])
            i += 3
        }
        assertTrue(gasterTop > headTop, "gaster top " + gasterTop + " head top " + headTop)
    }

    @Test
    fun broodBoundingBoxesMatchTheSpec() {
        val egg = Box(parseGltfMerged(bytes("brood/egg.glb")))
        val larva = Box(parseGltfMerged(bytes("brood/larva.glb")))
        val pupa = Box(parseGltfMerged(bytes("brood/pupa.glb")))
        for ((label, box) in listOf("egg" to egg, "larva" to larva, "pupa" to pupa)) {
            assertTrue(abs(box.size(0) - 1f) < 1e-3f, label + " length " + box.size(0))
            for (k in 0 until 3) assertTrue(abs(box.centre(k)) < 1e-3f, label + " centre " + k + " " + box.centre(k))
        }
        val eggRatio = egg.size(0) / egg.size(1)
        assertTrue(eggRatio in 1.15f..1.30f, "egg ratio " + eggRatio)
        assertTrue(abs(larva.size(1) - 3.1f / 7.2f) <= 0.03f, "larva height " + larva.size(1))
        assertTrue(abs(pupa.size(1) - 5.2f / 8.4f) <= 0.03f, "pupa height " + pupa.size(1))
    }

    @Test
    fun triangleBudgetsHold() {
        val limits = mapOf("queen" to 800, "egg" to 80, "larva" to 160, "pupa" to 120)
        for ((label, path) in assets) {
            val tris = Box(parseGltfMerged(bytes(path))).tris
            assertTrue(tris <= limits.getValue(label), label + " tris " + tris)
        }
        val larva = Box(parseGltfMerged(bytes("brood/larva.glb"))).tris
        assertTrue(800 + 200 * larva <= 32800)
    }
}
