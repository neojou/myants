package com.neojou.myants

/**
 * Startup wiring of world pointer input, HUD icon loading and the HUD (#92).
 * `myantsApp` calls this, so the order is covered by tests.
 *
 * Red-phase placeholder: keeps the a0ef2ce order (load, UI, input).
 */
internal suspend fun startHudAndInput(
    addInput: () -> Unit,
    loadIcons: suspend () -> Unit,
    addUi: () -> Unit,
    placeInputAfterUi: () -> Unit,
) {
    loadIcons()
    addUi()
    addInput()
}
