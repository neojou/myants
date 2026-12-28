package com.neojou.myants.render3d

import com.neojou.myants.render3d.actors.loadGlbOrFallback
import com.neojou.myants.render3d.actors.parseGltfAnt
import com.neojou.myants.render3d.actors.parseGltfAphid
import com.neojou.myants.render3d.actors.parseGltfMerged
import java.io.FileNotFoundException
import java.io.File
import java.nio.file.Files
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.runBlocking

/**
 * #52 (PR #88 QE gap): loader-level fallback. Goes through loadGlbOrFallback, the entry every
 * renderer loader (loadAnt, loadCritter, loadGreenAphid, loadMergedGlb) calls, including the
 * asset read, so a missing or broken glb must leave the procedural mesh, never throw, and warn once.
 */
class GlbLoaderFallbackTest {
    private lateinit var base: File

    @BeforeTest
    fun setUp() {
        base = Files.createTempDirectory("myants-glb-loader").toFile()
    }

    @AfterTest
    fun tearDown() {
        base.deleteRecursively()
    }

    /**
     * Desktop-style file lookup under [base]: bytes when the file exists, FileNotFoundException otherwise.
     * kool's own NativeAssetLoader and Assets.defaultLoader need KoolSetup, which headless tests do not have,
     * so the loader is injected into the same loadGlbOrFallback entry the renderers call.
     */
    private suspend fun loadBlob(path: String): Result<ByteArray> {
        val f = File(base, path)
        return if (f.isFile) Result.success(f.readBytes()) else Result.failure(FileNotFoundException(f.path))
    }

    private fun asset(path: String): File = File(base, path).also { it.parentFile.mkdirs() }

    private fun realGlb(path: String): ByteArray =
        listOf(File("assets/models/$path"), File("koolApp/assets/models/$path")).first { it.isFile }.readBytes()

    /** Same shape as the renderers: the model stays null (= procedural mesh) unless the loader returns one. */
    private class Slot<T : Any> { var model: T? = null }

    @Test
    fun intactFileThroughLoaderIsApplied() = runBlocking {
        asset("models/ants/worker_black.glb").writeBytes(realGlb("ants/worker_black.glb"))
        val warnings = mutableListOf<String>()
        val slot = Slot<Any>()
        val parsed = loadGlbOrFallback("models/ants/worker_black.glb", "worker", "block ants", { warnings += it }, ::loadBlob, ::parseGltfAnt)
        if (parsed != null) slot.model = parsed
        assertNotNull(slot.model)
        assertTrue(warnings.isEmpty(), "$warnings")
    }

    @Test
    fun missingFileKeepsProceduralMeshWithOneWarning() = runBlocking {
        for ((path, label, fallback) in cases) {
            val warnings = mutableListOf<String>()
            val slot = Slot<Any>()
            val parsed = loadGlbOrFallback(path, label, fallback, { warnings += it }, ::loadBlob, parsers.getValue(label))
            if (parsed != null) slot.model = parsed
            assertNull(slot.model, "$label missing")
            assertEquals(1, warnings.size, "$label $warnings")
            assertTrue("missing" in warnings[0] && label in warnings[0] && fallback in warnings[0], warnings[0])
        }
    }

    @Test
    fun invalidGlbBytesKeepProceduralMeshWithOneWarning() = runBlocking {
        val broken = mapOf<String, ByteArray>(
            "bad header" to realGlb("ants/worker_black.glb").copyOf().also { for (i in 0 until 4) it[i] = 0 },
            "truncated" to realGlb("ants/worker_black.glb").copyOf(20),
            "garbage" to ByteArray(64) { 0x5a },
        )
        for ((kind, bytes) in broken) {
            for ((path, label, fallback) in cases) {
                asset(path).writeBytes(bytes)
                val warnings = mutableListOf<String>()
                val slot = Slot<Any>()
                val parsed = loadGlbOrFallback(path, label, fallback, { warnings += it }, ::loadBlob, parsers.getValue(label))
                if (parsed != null) slot.model = parsed
                assertNull(slot.model, "$label $kind")
                assertEquals(1, warnings.size, "$label $kind $warnings")
                assertTrue("failed" in warnings[0] && label in warnings[0], warnings[0])
            }
        }
    }

    private val cases = listOf(
        Triple("models/ants/worker_black.glb", "worker", "block ants"),
        Triple("models/ants/soldier.glb", "soldier", "block ants"),
        Triple("models/insects/aphid_green.glb", "green aphid", "block aphids"),
        Triple("models/food/sugar.glb", "sugar", "sphere"),
    )

    private val parsers: Map<String, (ByteArray) -> Any> = mapOf(
        "worker" to ::parseGltfAnt,
        "soldier" to ::parseGltfAnt,
        "green aphid" to ::parseGltfAphid,
        "sugar" to ::parseGltfMerged,
    )

    @Test
    fun loaderThatThrowsKeepsProceduralMeshWithOneWarning() = runBlocking {
        val warnings = mutableListOf<String>()
        val slot = Slot<Any>()
        val parsed = loadGlbOrFallback(
            "models/ants/worker_black.glb", "worker", "block ants", { warnings += it },
            { throw java.io.IOException("read error") }, ::parseGltfAnt,
        )
        if (parsed != null) slot.model = parsed
        assertNull(slot.model)
        assertEquals(1, warnings.size, "$warnings")
        assertTrue("missing" in warnings[0] && "read error" in warnings[0], warnings[0])
    }

    @Test
    fun defaultWarningGoesToRenderWarnLog() = runBlocking {
        com.neojou.tools.MyLog.turnOffConsole()
        val before = com.neojou.tools.MyLog.getAll().size
        val parsed = loadGlbOrFallback(
            "models/ants/soldier.glb", "soldier", "block ants",
            loadBlob = ::loadBlob, parse = ::parseGltfAnt,
        )
        assertNull(parsed)
        var mine = emptyList<com.neojou.tools.LogEntry>()
        for (i in 0 until 100) {
            mine = com.neojou.tools.MyLog.getAll().drop(before).filter { "soldier glTF missing" in it.message }
            if (mine.isNotEmpty()) break
            kotlinx.coroutines.delay(20)
        }
        assertEquals(1, mine.size, "$mine")
        assertEquals(com.neojou.tools.LogLevel.WARN, mine[0].level)
        assertEquals("RENDER", mine[0].module)
    }
}
