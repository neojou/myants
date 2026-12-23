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

    // ---- A revision: tightly packed population / queen-age rows inside a fixed-width container ----

    /** Two colonies: `36 (18 對 18)`. Symbols follow the digits directly. */
    fun popSplitText(total: String, a: String, b: String, lang: UiLanguage): String =
        "$total ($a ${L10n.string(UiText.VERSUS, lang)} $b)"

    /** One colony: `18 (工:17 兵:1)`. */
    fun popSingleText(total: String, workers: String, soldiers: String, lang: UiLanguage): String =
        "$total (${L10n.string(UiText.WORKERS, lang)}:$workers ${L10n.string(UiText.SOLDIERS, lang)}:$soldiers)"

    /** Queen age: `0分 09秒`; seconds always two digits. */
    fun queenText(minutes: String, seconds: String, lang: UiLanguage): String =
        "$minutes${L10n.string(UiText.UNIT_MIN, lang)} ${queenSeconds(seconds)}${L10n.string(UiText.UNIT_SEC, lang)}"

    /** One drawn piece of a packed row: [digits] pieces use the HUD digit font, the others the label font. */
    data class Piece(val text: String, val digits: Boolean)

    /** Pieces of [popSplitText], in drawing order. HudPanel draws exactly these. */
    fun popSplitPieces(total: String, a: String, b: String, lang: UiLanguage): List<Piece> = listOf(
        Piece(total, true), Piece(" (", false), Piece(a, true),
        Piece(" ${L10n.string(UiText.VERSUS, lang)} ", false), Piece(b, true), Piece(")", false),
    )

    /** Pieces of [popSingleText], in drawing order. */
    fun popSinglePieces(total: String, workers: String, soldiers: String, lang: UiLanguage): List<Piece> = listOf(
        Piece(total, true), Piece(" (${L10n.string(UiText.WORKERS, lang)}:", false), Piece(workers, true),
        Piece(" ${L10n.string(UiText.SOLDIERS, lang)}:", false), Piece(soldiers, true), Piece(")", false),
    )

    /** Pieces of [queenText], in drawing order. */
    fun queenPieces(minutes: String, seconds: String, lang: UiLanguage): List<Piece> = listOf(
        Piece(minutes, true), Piece(L10n.string(UiText.UNIT_MIN, lang), false), Piece(" ", false),
        Piece(queenSeconds(seconds), true), Piece(L10n.string(UiText.UNIT_SEC, lang), false),
    )

    private fun slots(n: Int, digits: Int, digitSlotPx: Float) = n * digits * digitSlotPx

    /** Old split row width: 3 × POP slots + " (" + " vs " + ")". */
    fun popSplitContainerWidth(lang: UiLanguage, digitSlotPx: Float, textWidth: (String) -> Float): Float =
        slots(3, HudSlots.POP, digitSlotPx) + textWidth(" (") + textWidth(" ${L10n.string(UiText.VERSUS, lang)} ") + textWidth(")")

    /** Old single row width: 3 × POP slots + " (工:" + " 兵:" + ")". */
    fun popSingleContainerWidth(lang: UiLanguage, digitSlotPx: Float, textWidth: (String) -> Float): Float =
        slots(3, HudSlots.POP, digitSlotPx) + textWidth(" (${L10n.string(UiText.WORKERS, lang)}:") +
            textWidth(" ${L10n.string(UiText.SOLDIERS, lang)}:") + textWidth(")")

    /** Old queen row width: QUEEN_MIN slot + "分 " + QUEEN_SEC slot + "秒". */
    fun queenContainerWidth(lang: UiLanguage, digitSlotPx: Float, textWidth: (String) -> Float): Float =
        slots(1, HudSlots.QUEEN_MIN, digitSlotPx) + textWidth("${L10n.string(UiText.UNIT_MIN, lang)} ") +
            slots(1, HudSlots.QUEEN_SEC, digitSlotPx) + textWidth(L10n.string(UiText.UNIT_SEC, lang))

    /** Queen-age seconds always show two digits, e.g. "05". */
    fun queenSeconds(raw: String): String = raw.padStart(HudSlots.QUEEN_SEC, '0')
}
