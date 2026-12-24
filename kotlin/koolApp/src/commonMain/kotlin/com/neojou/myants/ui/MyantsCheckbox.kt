package com.neojou.myants.ui

import de.fabmax.kool.modules.ui2.*
import de.fabmax.kool.util.Color

/**
 * Resolved look of a [MyantsCheckbox] for a given state (pure, unit-tested). ART_DIRECTION: Checkbox states (#115).
 *
 * kool paints [background] while off and [fill] while on, cross-fading between them; [border] only while off
 * (or mid-animation); [mark] only while on (or mid-animation). So [background] carries the hover/pressed tint
 * of the off state and [fill] carries it for the on state, never both.
 */
data class CheckboxVisual(
    /** Box color while off. Fully transparent when disabled. */
    val background: Color,
    /** Box color while on. Fully transparent when disabled. */
    val fill: Color,
    /** Opaque frame kool draws while off. When disabled, the faint [MyantsTheme.colors.outline]. */
    val border: Color,
    /** Check mark. Transparent when disabled. */
    val mark: Color,
    /** 1dp frame around the box: visible only while on, transparent otherwise so nothing shifts on toggle. */
    val outline: Color,
    /** Label color override, or null to leave the surface default (#122 owns the enabled label). */
    val label: Color?,
    val clickable: Boolean,
    /** The state this visual was resolved for (always false when disabled). */
    val on: Boolean,
) {
    /** The box color for [on]. */
    val box: Color get() = if (on) fill else background
}

fun checkboxVisual(on: Boolean, enabled: Boolean, hovered: Boolean, pressed: Boolean): CheckboxVisual {
    val c = MyantsTheme.colors
    val clear = c.outline.withAlpha(0f)
    if (!enabled) {
        // Only "Bloom unavailable" is disabled today. It shows as off, whatever the stored state is.
        return CheckboxVisual(clear, clear, c.outline, clear, clear, c.onSurfaceDisabled, clickable = false, on = false)
    }
    val offRest = c.surfaceVariant
    val offTint = when {
        !on && pressed -> c.primaryPressed
        !on && hovered -> c.primaryHover
        else -> null
    }
    val onFill = when {
        on && pressed -> c.primaryVariant
        on && hovered -> MyantsTheme.over(c.primaryHover, c.primary)
        else -> c.primary
    }
    return CheckboxVisual(
        background = offTint?.let { MyantsTheme.over(it, offRest) } ?: offRest,
        fill = onFill,
        border = MyantsTheme.over(c.outlineStrong, offRest),
        mark = c.onPrimary,
        outline = if (on) c.primaryContainer else clear,
        label = null,
        clickable = true,
        on = on,
    )
}

/**
 * Checkbox in [MyantsTheme] colors (#115). Replaces kool's [Checkbox], whose defaults are orange/cyan.
 *
 * kool 0.19 has no hover, pressed or disabled for Checkbox, so this tracks pointer state itself (same
 * `onEnter`/`onHover`/`onExit` pattern as [TextButton]) and feeds [checkboxVisual] into `modifier.colors`.
 * The 1dp [CheckboxVisual.outline] is an overlay box on top of the checkbox; kool draws no frame for the on state.
 *
 * @param layout runs on the wrapper box: margins and alignment.
 * @param enabled false shows the off look and ignores clicks.
 */
fun UiScope.MyantsCheckbox(
    on: Boolean,
    enabled: Boolean = true,
    layout: UiScope.() -> Unit = {},
    onToggle: (Boolean) -> Unit,
) {
    Box {
        layout()
        val hovered = remember { mutableStateOf(false) }
        val pressed = remember { mutableStateOf(false) }
        val v = checkboxVisual(on, enabled, hovered.use(), pressed.use())
        Checkbox(on && enabled) {
            modifier
                .colors(
                    borderColor = v.border,
                    backgroundColor = v.background,
                    fillColor = v.fill,
                    checkMarkColor = v.mark,
                )
                .onEnter { hovered.set(true) }
                .onHover { pressed.set(it.pointer.isLeftButtonDown) }
                .onExit {
                    hovered.set(false)
                    pressed.set(false)
                }
                .onToggle {
                    pressed.set(false)
                    if (v.clickable) onToggle(it)
                }
        }
        // Drawn after the checkbox: kool paints a node's border before its children, so a border on this wrapper
        // would sit under the box edge. This overlay has no pointer callbacks, so hover and clicks reach the checkbox.
        Box {
            modifier
                .size(Grow.Std, Grow.Std)
                .border(RoundRectBorder(v.outline, MyantsTheme.radius.sm, MyantsTheme.stroke.selected))
        }
    }
}
