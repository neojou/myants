package com.neojou.myants.ui

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.delay
import kotlinx.coroutines.runBlocking
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * #92: HUD icons are loaded asynchronously. If the HUD is composed before the loads settle, the buttons whose
 * icon is still pending draw their text fallback. loadAll must therefore not return before every icon has
 * either loaded or failed, so the caller can build the HUD only after that.
 */
class HudIconsLoadAllTest {
    @Test
    fun loadAllReturnsOnlyAfterEveryIconHasSettled() = runBlocking {
        val paths = HudIcon.allAssetPaths().toList()
        val gate = CompletableDeferred<Unit>()
        val loaded = mutableMapOf<String, String>()
        HudIcons.loadAll(
            loader = { p ->
                // Later icons in the list finish later, like the 8-worker queue in kool 0.19.
                delay(5L * (paths.indexOf(p) + 1))
                if (p == paths.last()) gate.complete(Unit)
                Result.success("tex:$p")
            },
            onLoaded = { p, t -> loaded[p] = t },
            warn = { },
        )
        assertEquals(paths.toSet(), loaded.keys, "loadAll returned while icons were still loading")
        assertTrue(gate.isCompleted)
    }

    @Test
    fun loadAllWaitsForSlowIconsAndKeepsFailedOnesAsTextWithWarning() = runBlocking {
        val paths = HudIcon.allAssetPaths().toList()
        val failing = setOf(paths[2])
        val loaded = mutableMapOf<String, String>()
        val warnings = mutableListOf<String>()
        HudIcons.loadAll(
            loader = { p ->
                delay(if (p in failing) 1L else 20L)
                if (p in failing) Result.failure(IllegalStateException("boom")) else Result.success(p)
            },
            onLoaded = { p, t -> loaded[p] = t },
            warn = { warnings += it },
        )
        assertEquals(paths.toSet() - failing, loaded.keys)
        assertEquals(1, warnings.size)
        assertTrue(warnings[0].contains(paths[2]) && warnings[0].contains("text label"))
    }

    @Test
    fun everyHudIconPathIsRequested() = runBlocking {
        val requested = mutableListOf<String>()
        HudIcons.loadAll(
            loader = { p -> requested += p; Result.success(p) },
            onLoaded = { _, _ -> },
            warn = { },
        )
        assertEquals(HudIcon.allAssetPaths(), requested.toSet())
        assertEquals(HudIcon.allAssetPaths().size, requested.size)
    }
}
