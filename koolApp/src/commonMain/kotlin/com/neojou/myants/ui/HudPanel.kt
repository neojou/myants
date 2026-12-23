package com.neojou.myants.ui

import com.neojou.myants.AppSession
import de.fabmax.kool.modules.ui2.*
import de.fabmax.kool.scene.Scene

private val T = MyantsTheme.colors

/** Top-left status HUD (fps, population, food, queen) The inspect card floats separately ([addInspectCard]). The version stays in About. */
internal fun Scene.addHudPanel(session: AppSession) = addPanelSurface(
    backgroundColor = { T.surface },
    width = FitContent,
    height = FitContent,
) {
    installLanguageFont()
    modifier
        .align(AlignmentX.Start, AlignmentY.Top)
        .margin(MyantsTheme.space.screenEdge)
        .padding(MyantsTheme.space.s2)
        .background(RoundRectBackground(T.surface, MyantsTheme.radius.lg))
        .border(RoundRectBorder(T.outline, MyantsTheme.radius.lg, MyantsTheme.stroke.selected))
        .onPointer { it.pointer.consume() }
    val hud = session.hud
    // #136: label column = widest "label:" of the current language, measured with the label font.
    val lang = L10n.language.use()
    val labelFont = sizes.normalText
    val labelWidth = Dp.fromPx(HudLayout.labelColumnWidth(lang) { labelFont.textDimensions(it).width })
    val textWidth: (String) -> Float = { labelFont.textDimensions(it).width }
    val digitSlotPx = hudNumberWidth(1).px

    hudRow(UiText.HUD_FPS, labelWidth) {
        hudDigits(hud.fpsDigits.use(), HudSlots.FPS)
    }
    if (hud.popMany.use()) {
        Text(hud.pop.use()) {
            modifier.width(hudNumberWidth(HudSlots.MANY)).textAlignX(AlignmentX.Start)
        }
    } else if (hud.popSplit.use()) {
        hudRow(UiText.POPULATION, labelWidth) {
            // #136 A: packed text inside a container as wide as the old reserved slots.
            hudTight(HudLayout.popSplitContainerWidth(lang, digitSlotPx, textWidth)) {
                hudPackedDigits(hud.popDigits.use())
                Text(" (") { }
                hudPackedDigits(hud.colonyA.use())
                Text(" ${tr(UiText.VERSUS)} ") { }
                hudPackedDigits(hud.colonyB.use())
                Text(")") { }
            }
        }
    } else {
        hudRow(UiText.POPULATION, labelWidth) {
            hudTight(HudLayout.popSingleContainerWidth(lang, digitSlotPx, textWidth)) {
                hudPackedDigits(hud.popDigits.use())
                Text(" (${tr(UiText.WORKERS)}:") { }
                hudPackedDigits(hud.workers.use())
                Text(" ${tr(UiText.SOLDIERS)}:") { }
                hudPackedDigits(hud.soldiers.use())
                Text(")") { }
            }
        }
    }
    hudRow(UiText.PROTEIN, labelWidth) {
        hudDigits(hud.proteinDigits.use(), HudSlots.STOCK)
    }
    hudRow(UiText.SUGAR, labelWidth) {
        hudDigits(hud.sugarDigits.use(), HudSlots.STOCK)
    }
    hudRow(UiText.QUEEN_AGE, labelWidth) {
        hudTight(HudLayout.queenContainerWidth(lang, digitSlotPx, textWidth)) {
            hudPackedDigits(hud.queenMin.use())
            Text(tr(UiText.UNIT_MIN)) { }
            Text(" ") { }
            hudPackedDigits(HudLayout.queenSeconds(hud.queenSec.use()))
            Text(tr(UiText.UNIT_SEC)) { }
        }
    }
}.also { it.applyControlRadius() }

/** #136: one HUD row = label cell (fixed [labelWidth], left-aligned) + 6dp gap + value cells (numbers left-aligned). */
private fun UiScope.hudRow(key: UiText, labelWidth: Dp, values: UiScope.() -> Unit) {
    Row {
        Text(HudLayout.label(key, L10n.language.use())) {
            modifier.width(labelWidth).textAlignX(AlignmentX.Start)
        }
        Row {
            modifier.margin(start = MyantsTheme.space.gapGroup)
            values()
        }
    }
}

/** #136 A: fixed-width container; its packed content sits at the left, spare space falls after the last glyph. */
private fun UiScope.hudTight(widthPx: Float, content: UiScope.() -> Unit) {
    Row {
        modifier.width(Dp.fromPx(widthPx))
        content()
    }
}

/** Digits in the HUD digit font at their natural width (no reserved slots). */
private fun UiScope.hudPackedDigits(value: String) {
    Text(value) {
        modifier.font(UiFonts.firaDigits()).alignY(AlignmentY.Center)
    }
}

/** How many digits each HUD slot reserves. The font is unchanged. */
internal object HudSlots {
    const val FPS = 4
    const val POP = 5
    const val STOCK = 6
    const val QUEEN_MIN = 4
    const val QUEEN_SEC = 2
    const val MANY = 28
}

internal fun hudNumberWidth(digits: Int) = MyantsTheme.size.hudDigit * digits

private fun UiScope.hudDigits(value: String, digits: Int) {
    Text(value) {
        modifier
            .font(UiFonts.firaDigits())
            .width(hudNumberWidth(digits))
            .textAlignX(AlignmentX.Start)
            .alignY(AlignmentY.Center)
    }
}
