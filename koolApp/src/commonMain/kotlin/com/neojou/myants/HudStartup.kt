package com.neojou.myants

/**
 * Startup wiring of world pointer input, HUD icon loading and the HUD (#92).
 * `myantsApp` calls this, so the order is covered by tests.
 *
 * 1. [addInput] first, so world clicks, drags and the wheel work while the icons load.
 * 2. [loadIcons] (`HudIcons.loadAll`), which returns when every icon settled or its timeout passed.
 * 3. [addUi], so the HUD first appears with icons (or text only for icons that failed or timed out).
 * 4. [placeInputAfterUi], so the input scene updates after the UI scene again, as on main: a pointer
 *    event a HUD button uses is then not also treated as a world click.
 */
internal suspend fun startHudAndInput(
    addInput: () -> Unit,
    loadIcons: suspend () -> Unit,
    addUi: () -> Unit,
    placeInputAfterUi: () -> Unit,
) {
    addInput()
    loadIcons()
    addUi()
    placeInputAfterUi()
}
