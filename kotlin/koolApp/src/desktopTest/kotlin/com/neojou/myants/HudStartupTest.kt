package com.neojou.myants

import com.neojou.myants.ui.HudIcons
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * #92 follow-up: world pointer input is added before the HUD icons load, the HUD is built after loadAll returns
 * (also when loadAll returns because of its timeout), and the input scene is moved back after the UI scene.
 */
class HudStartupTest {
    private fun record(load: suspend () -> Unit): List<String> = runBlocking {
        val steps = mutableListOf<String>()
        startHudAndInput(
            addInput = { steps += "input" },
            loadIcons = { steps += "load-start"; load(); steps += "load-end" },
            addUi = { steps += "ui" },
            placeInputAfterUi = { steps += "input-after-ui" },
        )
        steps
    }

    @Test
    fun inputIsAddedBeforeIconsLoadAndUiIsBuiltAfterTheySettle() {
        assertEquals(listOf("input", "load-start", "load-end", "ui", "input-after-ui"), record { })
    }

    @Test
    fun uiIsStillBuiltWhenIconLoadingTimesOut(): Unit = runBlocking {
        val never = CompletableDeferred<Unit>()
        val steps = mutableListOf<String>()
        withTimeout(5_000) {
            startHudAndInput(
                addInput = { steps += "input" },
                loadIcons = {
                    steps += "load"
                    HudIcons.loadAll(
                        loader = { never.await(); Result.success(it) },
                        onLoaded = { _, _ -> },
                        warn = { },
                        timeoutMs = 50,
                    )
                },
                addUi = { steps += "ui" },
                placeInputAfterUi = { steps += "input-after-ui" },
            )
        }
        assertEquals(listOf("input", "load", "ui", "input-after-ui"), steps)
        never.complete(Unit)
    }
}
