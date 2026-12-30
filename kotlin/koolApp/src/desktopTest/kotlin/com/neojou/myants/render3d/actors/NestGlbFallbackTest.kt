package com.neojou.myants.render3d.actors

import com.neojou.myants.render3d.WorldPalette
import com.neojou.myants.render3d.nest.NestLitModels
import com.neojou.myants.sim.Nest
import com.neojou.myants.sim.NestNodeKind
import com.neojou.myants.sim.Rng
import com.neojou.myants.sim.SimConfig
import kotlinx.coroutines.runBlocking
import java.io.File
import java.io.FileNotFoundException
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * #149: outdoor nest entrance mound and right-side dynamic cutaway glTF modules.
 * Verifies load/fallback behavior, geometry bounds, normal limits, triangle budgets,
 * dynamic Nest.growStage() instance capacity, and unchanged palette colors.
 */
class NestGlbFallbackTest {
    private val assets = mapOf(
        "nest entrance" to "nature/nest_entrance.glb",
        "chamber rim" to "nest/chamber_rim.glb",
        "tunnel seg" to "nest/tunnel_seg.glb",
        "chamber floor" to "nest/chamber_floor.glb",
    )

    private fun bytes(path: String): ByteArray =
        listOf(File("assets/models/$path"), File("koolApp/assets/models/$path")).first { it.isFile }.readBytes()

    private class Box(val mesh: AntMesh) {
        val min = FloatArray(3) { Float.POSITIVE_INFINITY }
        val max = FloatArray(3) { Float.NEGATIVE_INFINITY }
        val tris: Int = mesh.indices.size / 3

        init {
            var i = 0
            while (i < mesh.positions.size) {
                for (k in 0 until 3) {
                    val v = mesh.positions[i + k]
                    if (v < min[k]) min[k] = v
                    if (v > max[k]) max[k] = v
                }
                i += 3
            }
        }

        fun size(k: Int): Float = max[k] - min[k]
        fun centre(k: Int): Float = (min[k] + max[k]) * 0.5f
    }

    @Test
    fun intactAssetsParseWithoutWarnings() {
        for ((label, path) in assets) {
            val warnings = mutableListOf<String>()
            val parsed = parseGlbOrFallback(label, "flattened spheres", Result.success(bytes(path)), { warnings += it }, ::parseGltfMerged)
            assertNotNull(parsed, label)
            assertTrue(warnings.isEmpty(), "$label $warnings")
        }
    }

    @Test
    fun missingCorruptTruncatedAndThrowingLoaderFallBackWithOneWarning() = runBlocking {
        for ((label, path) in assets) {
            val full = bytes(path)

            val missingWarn = mutableListOf<String>()
            assertNull(
                loadGlbOrFallback(path, label, "fallback", { missingWarn += it }, { Result.failure(FileNotFoundException("missing")) }, ::parseGltfMerged),
                "$label missing",
            )
            assertEquals(1, missingWarn.size, "$label missing warn")

            val throwWarn = mutableListOf<String>()
            assertNull(
                loadGlbOrFallback(path, label, "fallback", { throwWarn += it }, { throw IllegalStateException("io boom") }, ::parseGltfMerged),
                "$label throwing loader",
            )
            assertEquals(1, throwWarn.size, "$label throwing warn")

            val corrupt = full.copyOf().also { for (i in 0 until 4) it[i] = 0 }
            val corruptWarn = mutableListOf<String>()
            assertNull(
                parseGlbOrFallback(label, "fallback", Result.success(corrupt), { corruptWarn += it }, ::parseGltfMerged),
                "$label corrupt",
            )
            assertEquals(1, corruptWarn.size, "$label corrupt warn")

            for (cut in listOf(0, 11, 20, full.size / 2, full.size - 1)) {
                val truncWarn = mutableListOf<String>()
                assertNull(
                    parseGlbOrFallback(label, "fallback", Result.success(full.copyOf(cut)), { truncWarn += it }, ::parseGltfMerged),
                    "$label cut $cut",
                )
                assertEquals(1, truncWarn.size, "$label cut $cut warn")
            }
        }
    }

    @Test
    fun nestEntranceGeometryMatchesSpec() {
        val box = Box(parseGltfMerged(bytes("nature/nest_entrance.glb")))
        // Average outer radius 46 (diameter 92), irregular +-6..10%, skirt down to -2.5, rim <= 2.4.
        assertTrue(box.size(0) in 90f..112f, "entrance X span ${box.size(0)}")
        assertTrue(box.size(2) in 90f..112f, "entrance Z span ${box.size(2)}")
        assertTrue(abs(box.centre(0)) < 5f, "entrance X centre ${box.centre(0)}")
        assertTrue(abs(box.centre(2)) < 5f, "entrance Z centre ${box.centre(2)}")
        assertTrue(box.max[1] in 1.8f..2.4f, "entrance rim top ${box.max[1]}")
        assertTrue(box.min[1] <= -2.4f, "entrance bottom skirt ${box.min[1]}")

        // Central hole floor must form a clear concave depression (>= 1.5 units below rim top).
        var centerMinY = Float.POSITIVE_INFINITY
        val p = box.mesh.positions
        var i = 0
        while (i < p.size) {
            if (hypot(p[i], p[i + 2]) < 12f) {
                centerMinY = minOf(centerMinY, p[i + 1])
            }
            i += 3
        }
        assertTrue(box.max[1] - centerMinY >= 1.5f, "entrance depression ${box.max[1] - centerMinY}")
    }

    @Test
    fun cutawayModulesMatchBoundsThicknessAndNormalLimits() {
        val rim = Box(parseGltfMerged(bytes("nest/chamber_rim.glb")))
        val tunnel = Box(parseGltfMerged(bytes("nest/tunnel_seg.glb")))
        val floor = Box(parseGltfMerged(bytes("nest/chamber_floor.glb")))

        for ((label, box) in listOf("chamber_rim" to rim, "tunnel_seg" to tunnel, "chamber_floor" to floor)) {
            assertTrue(box.size(0) in 0.94f..1.06f, "$label X size ${box.size(0)}")
            assertTrue(box.size(1) in 0.94f..1.06f, "$label Y size ${box.size(1)}")
            assertTrue(abs(box.centre(0)) < 0.03f, "$label X centre ${box.centre(0)}")
            assertTrue(abs(box.centre(1)) < 0.03f, "$label Y centre ${box.centre(1)}")
            assertTrue(box.min[2] >= -0.001f && box.max[2] <= 0.04f, "$label Z range [${box.min[2]}, ${box.max[2]}]")
        }

        // Max world Z including thickness at large chamber scale (160 px) must stay <= 0.45.
        val maxFloorZ = NestLitModels.CHAMBER_FLOOR_Z + floor.max[2] * NestLitModels.DEPTH_SQUASH * 160f
        assertTrue(maxFloorZ <= 0.45f, "maxFloorZ $maxFloorZ")

        // chamber_rim outer ring radius deviation must stay within +-3..6% of mean radius.
        val rimPos = rim.mesh.positions
        val outerRadii = mutableListOf<Float>()
        var ri = 0
        while (ri < rimPos.size) {
            if (rimPos[ri + 2] < 0.001f) {
                outerRadii += hypot(rimPos[ri], rimPos[ri + 1])
            }
            ri += 3
        }
        val meanRimR = outerRadii.average().toFloat()
        val maxRimDev = outerRadii.maxOf { abs(it - meanRimR) / meanRimR }
        assertTrue(maxRimDev in 0.03f..0.06f, "chamber_rim outer dev $maxRimDev")

        // chamber_floor normals must stay within 15 deg of +Z to protect #148 brood/queen contrast >= 3.0.
        val minNz = cos(15.0 * PI / 180.0).toFloat()
        val n = floor.mesh.normals
        var i = 0
        while (i < n.size) {
            assertTrue(n[i + 2] >= minNz, "floor normal z ${n[i + 2]} < $minNz")
            i += 3
        }
    }

    @Test
    fun triangleBudgetsHold() {
        val entrance = Box(parseGltfMerged(bytes("nature/nest_entrance.glb"))).tris
        val rim = Box(parseGltfMerged(bytes("nest/chamber_rim.glb"))).tris
        val floor = Box(parseGltfMerged(bytes("nest/chamber_floor.glb"))).tris
        val tunnel = Box(parseGltfMerged(bytes("nest/tunnel_seg.glb"))).tris
        assertTrue(entrance in 1..400, "entrance tris $entrance")
        assertTrue(rim in 1..96, "rim tris $rim")
        assertTrue(floor in 1..72, "floor tris $floor")
        assertTrue(tunnel in 1..36, "tunnel tris $tunnel")
        val worstCase = 28 * rim + 28 * floor + 3727 * tunnel
        assertTrue(worstCase <= 138_876, "worst-case cutaway tris $worstCase")
    }

    @Test
    fun nestGrowStageStaysWithinInstanceCapacity() {
        Rng.seed(12345)
        val nest = Nest()
        val initialNodes = nest.nodes.size
        assertTrue(nest.growStage(), "first growStage should succeed")
        assertTrue(nest.nodes.size > initialNodes, "growStage should add chamber + tunnel nodes")
        val maxExtra = SimConfig.nest.maxExtraChambers
        while (nest.extraChambers < maxExtra && nest.growStage()) { /* grow to maxExtraChambers */ }
        val chambers = nest.nodes.count { it.type == NestNodeKind.CHAMBER }
        val tunnels = nest.nodes.size - chambers
        val totalHoleInstances = chambers * 2 + tunnels
        assertTrue(chambers > 1, "expected multiple chambers, got $chambers")
        assertTrue(totalHoleInstances <= 4096, "totalHoleInstances $totalHoleInstances > 4096")
    }

    @Test
    fun basePaletteColorsUnchanged() {
        assertEquals(0.09f, WorldPalette.nestChamber.r, 1e-5f)
        assertEquals(0.06f, WorldPalette.nestChamber.g, 1e-5f)
        assertEquals(0.045f, WorldPalette.nestChamber.b, 1e-5f)
        assertEquals(0.13f, WorldPalette.nestTunnel.r, 1e-5f)
        assertEquals(0.09f, WorldPalette.nestTunnel.g, 1e-5f)
        assertEquals(0.065f, WorldPalette.nestTunnel.b, 1e-5f)
        assertEquals(0.64f, WorldPalette.nestChamberRim.r, 1e-5f)
        assertEquals(0.49f, WorldPalette.nestChamberRim.g, 1e-5f)
        assertEquals(0.36f, WorldPalette.nestChamberRim.b, 1e-5f)
        assertEquals(0.22f, WorldPalette.nestSoil.r, 1e-5f)
        assertEquals(0.15f, WorldPalette.nestSoil.g, 1e-5f)
        assertEquals(0.11f, WorldPalette.nestSoil.b, 1e-5f)
        assertEquals(0.18f, WorldPalette.nestSoilDeep.r, 1e-5f)
        assertEquals(0.12f, WorldPalette.nestSoilDeep.g, 1e-5f)
        assertEquals(0.09f, WorldPalette.nestSoilDeep.b, 1e-5f)
    }
}
