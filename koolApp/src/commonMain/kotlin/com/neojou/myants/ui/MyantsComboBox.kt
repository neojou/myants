package com.neojou.myants.ui

import de.fabmax.kool.modules.ui2.*
import de.fabmax.kool.util.Color

/**
 * Resolved look of a [MyantsComboBox] (pure, unit-tested). ART_DIRECTION: ComboBox (#121, Artist #115 §6).
 * Every color here replaces a kool 0.19 default (`#286474`, `#219EBC`, ...).
 */
data class ComboBoxVisual(
    val textBackground: Color,
    val textBackgroundHover: Color,
    val text: Color,
    /** Expander (arrow) box. Same as the field so field and arrow read as one control. */
    val expander: Color,
    val expanderHover: Color,
    val expanderArrow: Color,
    /** Opaque: the popup floats over the world and other panels. */
    val popupBackground: Color,
    val popupText: Color,
    /** Item under the pointer. */
    val popupHover: Color,
    val popupHoverText: Color,
    /** Opaque, [MyantsTheme.colors.outlineStrong] over [popupBackground]. */
    val popupBorder: Color,
    /** 1dp frame around the field: the field fill alone is about 1.0:1 against the panel. */
    val frame: Color,
)

fun comboBoxVisual(): ComboBoxVisual {
    val c = MyantsTheme.colors
    val field = c.surfaceVariant
    val fieldHover = MyantsTheme.over(c.primaryHover, field)
    val popup = c.surfaceRaised.withAlpha(1f)
    return ComboBoxVisual(
        textBackground = field,
        textBackgroundHover = fieldHover,
        text = c.onSurface,
        expander = field,
        expanderHover = fieldHover,
        expanderArrow = c.onSurface,
        popupBackground = popup,
        popupText = c.onSurface,
        popupHover = c.primary,
        popupHoverText = c.primaryContainer,
        popupBorder = MyantsTheme.over(c.outlineStrong, popup),
        frame = c.outlineStrong,
    )
}

/** Look of one popup item (#133, Artist issuecomment-7797187248). [background] null = the popup background shows. */
data class ComboItemVisual(
    val background: Color?,
    val text: Color,
    val showBar: Boolean,
    val bar: Color,
)

/**
 * Selected item: left bar `primaryContainer`, background and text as a normal item.
 * Hover keeps the #121 hover look; selected + hover keeps the bar, so selection and hover stay separate.
 */
fun comboItemVisual(selected: Boolean, hovered: Boolean): ComboItemVisual {
    val v = comboBoxVisual()
    return ComboItemVisual(
        background = if (hovered) v.popupHover else null,
        text = if (hovered) v.popupHoverText else v.popupText,
        showBar = selected,
        bar = MyantsTheme.colors.primaryContainer,
    )
}

/** Selected-item bar: 3x16dp, 3dp from the item's left edge, vertically centered, 1.5dp rounded ends. */
val COMBO_SELECTED_BAR_WIDTH: Dp = Dp(3f)
val COMBO_SELECTED_BAR_HEIGHT: Dp = Dp(16f)
val COMBO_SELECTED_BAR_INSET: Dp = Dp(3f)
val COMBO_SELECTED_BAR_RADIUS: Dp = Dp(1.5f)

/**
 * ComboBox in [MyantsTheme] colors (#121). Replaces kool's [ComboBox], whose defaults are cyan.
 * kool already tracks hover for the field and the popup items, so only colors are set; the 1dp [ComboBoxVisual.frame]
 * is a wrapper box. Corners follow [applyControlRadius].
 *
 * @param layout runs on the wrapper box: margins and width, e.g. `modifier.width(Grow.Std)`.
 */
fun UiScope.MyantsComboBox(
    items: List<String>,
    selectedIndex: Int,
    layout: UiScope.() -> Unit = {},
    onItemSelected: (Int) -> Unit,
) {
    val v = comboBoxVisual()
    Box {
        modifier
            .width(Grow.Std)
            .padding(MyantsTheme.stroke.selected)
            .border(RoundRectBorder(v.frame, MyantsTheme.radius.md, MyantsTheme.stroke.selected))
        layout()
        ComboBox {
            modifier
                .width(Grow.Std)
                .items(items)
                .selectedIndex(selectedIndex)
                .onItemSelected(onItemSelected)
                .colors(v)
            val combo = modifier
            val popup = popupMenu
            val field = uiNode
            popup.popupContent = Composable { comboPopup(v, combo, popup, field.widthPx) }
        }
    }
}

/**
 * Popup list in [MyantsTheme] colors. kool's own popup puts a `LazyColumn` on top of [ComboBoxVisual.popupBackground],
 * and that list paints `backgroundVariant` (`#143D52`) over it, so `popupBackgroundColor` never shows.
 * This list has no background of its own, and the popup is at least as wide as the field.
 * The popup root node takes the frame and fill, as kool's own popup does.
 */
private fun UiScope.comboPopup(v: ComboBoxVisual, combo: ComboBoxModifier, popup: AutoPopup, fieldWidthPx: Float) {
    val hovered = remember { mutableStateOf(-1) }
    val hoveredNow = hovered.use()
    val r = MyantsTheme.radius.md
    // The popup scope's own node is the popup root, which kool styles directly (not through a child).
    modifier
        .zLayer(UiSurface.LAYER_POPUP)
        .background(RoundRectBackground(v.popupBackground, r))
        .border(RoundRectBorder(v.popupBorder, r, MyantsTheme.stroke.selected))
        .padding(MyantsTheme.space.s1)
    if (fieldWidthPx > 0f) modifier.width(Dp.fromPx(fieldWidthPx))
    Column {
        modifier.width(Grow.Std)
        combo.items.forEachIndexed { i, item ->
            val hot = hoveredNow == i
            val iv = comboItemVisual(selected = i == combo.selectedIndex, hovered = hot)
            // Item container: hover look, hover tracking and click live here, so the bar inside cannot swallow a click.
            Box {
                modifier
                    .width(Grow.Std)
                    .background(iv.background?.let { RoundRectBackground(it, MyantsTheme.radius.sm) })
                    .onEnter { hovered.set(i) }
                    .onExit { if (hovered.value == i) hovered.set(-1) }
                    .onClick {
                        combo.onItemSelected?.invoke(i)
                        popup.hide()
                        hovered.set(-1)
                    }
                Text(item.toString()) {
                    modifier
                        .width(Grow.Std)
                        .padding(horizontal = sizes.gap, vertical = sizes.smallGap)
                        .textColor(iv.text)
                }
                if (iv.showBar) comboSelectedBar(iv.bar)
            }
        }
    }
}

/**
 * Left bar of the selected popup item (#133). Drawn in the item's left padding, so text positions do not move.
 * No pointer callbacks, so a click on the bar reaches the item container and selects the item (P10).
 */
private fun UiScope.comboSelectedBar(color: Color) {
    Box {
        modifier
            .size(COMBO_SELECTED_BAR_WIDTH, COMBO_SELECTED_BAR_HEIGHT)
            .align(AlignmentX.Start, AlignmentY.Center)
            .margin(start = COMBO_SELECTED_BAR_INSET)
            .background(RoundRectBackground(color, COMBO_SELECTED_BAR_RADIUS))
    }
}

private fun ComboBoxModifier.colors(v: ComboBoxVisual): ComboBoxModifier {
    textColor = v.text
    textBackgroundColor = v.textBackground
    textBackgroundHoverColor = v.textBackgroundHover
    expanderColor = v.expander
    expanderHoverColor = v.expanderHover
    expanderArrowColor = v.expanderArrow
    popupBackgroundColor = v.popupBackground
    popupTextColor = v.popupText
    popupHoverColor = v.popupHover
    popupHoverTextColor = v.popupHoverText
    popupBorderColor = v.popupBorder
    return this
}
