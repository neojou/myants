package com.neojou.myants.ui

/** #136: pure helpers for the two-column HUD (label column + value column). */
internal object HudLayout {
    /** The five HUD rows, top to bottom: fps, population, protein, sugar, queen age. */
    val labelKeys = listOf(UiText.HUD_FPS, UiText.POPULATION, UiText.PROTEIN, UiText.SUGAR, UiText.QUEEN_AGE)

    /** Label text including its colon, without a trailing space; the column gap is a fixed 6dp instead. */
    fun label(key: UiText, lang: UiLanguage): String = "${L10n.string(key, lang)}:"

    /** Width of the label column: the widest label (with colon) of [lang], measured by [widthOf]. */
    fun labelColumnWidth(lang: UiLanguage, widthOf: (String) -> Float): Float =
        labelKeys.maxOf { widthOf(label(it, lang)) }

    /** Queen-age seconds always show two digits, e.g. "05". */
    fun queenSeconds(raw: String): String = raw.padStart(HudSlots.QUEEN_SEC, '0')
}
