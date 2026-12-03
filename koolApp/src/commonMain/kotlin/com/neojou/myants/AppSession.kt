package com.neojou.myants

import com.neojou.myants.render3d.RenderMode
import com.neojou.myants.render3d.RingSpace
import com.neojou.myants.render3d.ScatterLayout
import com.neojou.myants.render3d.InspectRing
import com.neojou.myants.session.toRing
import com.neojou.myants.render3d.quality.QualityPreset
import com.neojou.myants.session.CameraState
import com.neojou.myants.session.CinemaDirector
import com.neojou.myants.session.HudState
import com.neojou.myants.session.SimClock
import com.neojou.myants.session.ToolController
import com.neojou.myants.session.FpsCounter
import com.neojou.myants.session.ShotPose
import com.neojou.myants.session.TunerOverrides
import com.neojou.myants.session.Panel
import com.neojou.myants.session.ViewState
import com.neojou.myants.ui.L10n
import com.neojou.myants.ui.UiLanguage
import com.neojou.myants.session.buildAnalyseLines
import com.neojou.myants.sim.Ant
import com.neojou.myants.sim.AntKind
import com.neojou.myants.sim.AntPlace
import com.neojou.myants.sim.InsectKind
import com.neojou.myants.sim.PerformanceManager
import com.neojou.myants.sim.QualityLevel
import com.neojou.myants.sim.Rng
import com.neojou.myants.sim.SimConfig
import com.neojou.myants.sim.World
import com.neojou.tools.LogLevel
import com.neojou.tools.MyLog
import de.fabmax.kool.modules.ui2.mutableStateOf
import de.fabmax.kool.pipeline.Texture2d
import de.fabmax.kool.scene.Scene
import de.fabmax.kool.util.Color
import de.fabmax.kool.util.Time

/**
 * Composition root of the live session (#7): [SimClock], [CameraState], [ToolController],
 * [ViewState] (prefs + panels + settings format), [HudState] and [CinemaDirector].
 * Public properties delegate to those parts so UI and render code stay unchanged.
 * Cinema picks use [kotlin.random.Random], never [Rng].
 */
class AppSession(launch: LaunchConfig) {
    val clock = SimClock()
    val camera = CameraState()
    val tools = ToolController()
    val view = ViewState()
    val hud = HudState()
    val cine = CinemaDirector()

    val speeds: DoubleArray get() = clock.speeds
    var speedIndex by clock::speedIndex
    var paused by clock::paused
    /** Render animation time; frozen only for specimen shots (#83). */
    val animTime: Double get() = clock.animTime
    /** True for shot=specimen* until the user resumes; nothing visual may follow wall time then (#83). */
    val animFrozen: Boolean get() = clock.animFrozen
    /** Last frame delta for render code; 0 while [animFrozen] (#83). */
    var renderDt: Double = 0.0
        private set
    var tool by tools::tool
    var inspectedAnt by tools::inspectedAnt
    val inspect get() = tools.inspect
    var camX by camera::x
    var camY by camera::y
    var zoom by camera::zoom

    var showPheromones by view::showPheromones
    var pheromoneStrength by view::pheromoneStrength
    var antColor by view::antColor
    var dayNight by view::dayNight
    var dayNightStrength by view::dayNightStrength
    var cinema by view::cinema
    var renderer by view::renderer
    var cameraPitchDeg by view::cameraPitchDeg
    var bloomUser by view::bloomUser
    var ssaoUser by view::ssaoUser
    var weatherUser by view::weatherUser
    var shadowsUser by view::shadowsUser
    var grassDensity by view::grassDensity
    var showGrafik by view::showGrafik
    var showParams by view::showParams
    var showStats by view::showStats
    var showAnalyse by view::showAnalyse
    var showAbout by view::showAbout

    /** Restart confirmation. Not saved. Cancel leaves the world alone. */
    var restartPrompt: Boolean = false

    /** Language menu. Not saved. Choosing a language does not rebuild the world. */
    val languageMenu = mutableStateOf(false)

    val hudFps get() = hud.fps
    val hudPop get() = hud.pop
    val hudFood get() = hud.food
    val hudQueen get() = hud.queen
    val history get() = hud.history

    var renderTierBias: Int = 0

    /** HUD subscription for [userFollow]. Declared first so the initial value goes through the setter. */
    val following = mutableStateOf(false)
    var userFollow: Boolean = false
        set(value) {
            field = value
            following.value = value
        }
    var nest3dActive: Boolean = false
    val noBloom: Boolean = launch.noBloom
    val shot: String? = launch.shot
    val shotOut: String? = launch.shotOut
    private val specimenCritter: InsectKind = launch.specimenCritter ?: InsectKind.LADYBUG
    private val specimenCaste: AntKind = launch.specimenCaste ?: AntKind.WORKER

    var classicScene: Scene? = null
    var worldScene: Scene? = null
    var nestOverlay: Scene? = null
    var nestPresent: Scene? = null
    var uiScene: Scene? = null
    var nestTexture: Texture2d? = null
    var screenshotRequested: Boolean = false
    var worldSerial: Int = 1
    var fpsShownPublic: Int = 0
    var gpuMs: Float = 0f

    val revision = mutableStateOf(0)

    /** Toolbar fields. Equal writes do not recompose. Side panels still use [revision]. */
    val pausedState = mutableStateOf(false)
    val speedLabelState = mutableStateOf("1x")
    val toolState = mutableStateOf(SimTool.INSPECT)
    val rainingState = mutableStateOf(false)
    val colonyCountState = mutableStateOf(1)
    /** [com.neojou.myants.session.ViewState.openMask]; panel buttons show selected while their panel is open. */
    val openPanelsState = mutableStateOf(0)

    val analyseLines = ArrayList<AnalyseLine>()

    var world: World
    val seed: Int
    internal var deadFrames: Int = 0
    internal val fps = FpsCounter()
    internal val fpsShown: Int get() = fps.shown
    internal val settings = SettingsStore()
    internal val overrides = TunerOverrides()

    init {
        val saved = settings.read()?.let { ViewState.parse(it) } ?: emptyMap()
        var colonies = 2
        var quality = QualityLevel.MEDIUM
        saved["colonies"]?.toIntOrNull()?.let { colonies = it.coerceIn(1, 2) }
        saved["quality"]?.let { parseQuality(it)?.let { q -> quality = q } }
        saved["speed"]?.toDoubleOrNull()?.let { clock.restoreSpeed(it) }
        view.applySaved(saved)
        L10n.language.value = view.language
        launch.colonies?.let { colonies = it.coerceIn(1, 2) }
        if (launch.specimenRival && shot?.startsWith("specimen") == true) colonies = 2 // #109: the rival specimen needs colony 1
        launch.quality?.let { quality = it }
        PerformanceManager.lockQuality = launch.lockQuality
        if (launch.lockQuality) MyLog.add("PERF", "Quality locked: auto-downgrade is off for this run.", LogLevel.INFO)
        launch.renderer?.let { renderer = it }
        overrides.load(saved)
        seed = launch.seed ?: wallClockSeed()
        Rng.seed(seed)
        SimConfig.colonyCount = colonies
        PerformanceManager.setQuality(quality)
        world = World()
        resetCamera(fromUser = false)
        if (ShotPose.apply(shot, world, camera, specimenCritter, specimenCaste, launch.specimenRival)) {
            // #76 specimen: freeze sim and keep the cinematic camera off, in memory only (not saved).
            clock.paused = true
            clock.animFrozen = true
            cine.pausedUntil = Double.POSITIVE_INFINITY
        }
        publishChrome()
    }

    fun applyRendererVisibility() {
        val classic = renderer == RenderMode.CLASSIC
        classicScene?.isVisible = classic
        worldScene?.isVisible = !classic
        nestOverlay?.isVisible = !classic && !nest3dActive
        nestPresent?.isVisible = !classic && nest3dActive
    }

    val colonies: Int get() = SimConfig.colonyCount

    fun bump() {
        revision.value = revision.value + 1
        publishChrome()
    }

    /** Copies the toolbar fields into their states. Call after the world exists. */
    fun publishChrome() {
        pausedState.value = paused
        speedLabelState.value = speedLabel()
        toolState.value = tool
        rainingState.value = world.raining
        colonyCountState.value = colonies
        openPanelsState.value = view.openMask()
    }

    fun notifyInput() = cine.notifyInput(Time.gameTime)

    fun tick(dt: Float) {
        renderDt = clock.renderDt(dt.toDouble())
        val now = Time.gameTime
        if (fps.frame(now)) {
            fpsShownPublic = fpsShown
            if (!clock.animFrozen) PerformanceManager.monitorFps(fpsShown.toDouble(), (now * 1000.0).toLong())
        }
        if (!paused) {
            clock.advance(dt.toDouble()) { stepSim() }
            val decided = world.totalAntCount() == 0 || world.colonies.any { it.queen.dead }
            if (decided) {
                deadFrames++
                if (deadFrames > 480) restart(fromUser = false)
            } else {
                deadFrames = 0
            }
        } else {
            clock.advance(dt.toDouble()) { } // paused: no sim ticks, animation time still runs (#83)
        }
        if (!userFollow && cinema) cine.update(world, camera, now)
        if (userFollow) {
            val anchor = followAnchor()
            if (anchor == null || !cine.updateUserFollow(camera, anchor.first, anchor.second)) userFollow = false
        }
        hud.sync(world, fpsShown, now)
    }

    private fun stepSim() {
        world.update()
        if (world.age % 60 == 0) {
            tools.refresh(world, leafSpots())
            hud.recordSample(world)
        }
    }

    fun stepOnce() {
        if (!paused) return
        stepSim()
        hud.sync(world, fpsShown, Time.gameTime, force = true)
        bump()
    }

    fun selectTool(next: SimTool) {
        tool = next
        notifyInput()
        publishChrome()
    }

    fun togglePause() { clock.togglePause(); notifyInput(); publishChrome() }
    fun stepSpeed(dir: Int) { clock.stepSpeed(dir); save(); notifyInput(); publishChrome() }
    fun zoomBy(factor: Double) { zoomAt(factor, camX, camY); notifyInput() }
    fun zoomAt(factor: Double, anchorX: Double, anchorY: Double) = camera.zoomAt(factor, anchorX, anchorY)
    fun pan(dxPx: Float, dyPx: Float, fit: Float) { if (camera.pan(dxPx, dyPx, fit)) notifyInput() }
    fun resetCamera(fromUser: Boolean = true) { camera.reset(); if (fromUser) notifyInput() }
    fun clampCamera(leftW: Float, winH: Float) = camera.clamp(leftW, winH)
    fun fitScale(leftW: Float, winH: Float): Double = camera.fitScale(leftW, winH)
    fun screenToWorld(px: Float, py: Float, leftW: Float, winH: Float): Pair<Double, Double> =
        camera.screenToWorld(px, py, leftW, winH)
    fun clickWorld(wx: Double, wy: Double) {
        notifyInput()
        tools.apply(world, wx, wy, leafSpots())
        if (followAnchor() == null) userFollow = false
        bump()
    }

    /**
     * World point the camera may follow. Nest picks have no anchor.
     * A world ant that left the map or ran out of energy has none either.
     */
    /** The only view render3d gets of this session (#47). */
    val renderBridge: com.neojou.myants.session.SessionRenderBridge by lazy { com.neojou.myants.session.SessionRenderBridge(this) }

    /** Ring for the current Inspect hit, or null with nothing picked. Read by render3d (#47). */
    internal val inspectRingNow: InspectRing? get() = tools.inspectTarget()?.toRing()

    internal fun followAnchor(): Pair<Double, Double>? {
        val current = tools.inspectTarget() ?: return null
        val ring = current.toRing()
        if (ring.space != RingSpace.WORLD) return null
        val ant = current.ant
        if (ant != null && (ant.location != AntPlace.WORLD || ant.energy <= 0.0)) return null
        return ring.x to ring.y
    }

    internal fun leafSpots() = ScatterLayout.leafSpots(
        seed,
        worldSerial,
        QualityPreset.from(PerformanceManager.level, renderTierBias),
        grassDensity,
    )
    internal fun save() {
        settings.write(view.encode(speeds[speedIndex], SimConfig.colonyCount, PerformanceManager.level.name, overrides.values))
    }
}
