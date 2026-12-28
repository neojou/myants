package com.neojou.myants.session

import com.neojou.myants.AnalyseLine
import com.neojou.myants.sim.AntKind
import com.neojou.myants.sim.AntPlace
import com.neojou.myants.sim.Insect
import com.neojou.myants.sim.InsectKind
import com.neojou.myants.sim.SimConfig
import com.neojou.myants.sim.World

/** `--shot` presets: time of day, rain, close-up zoom. Moved verbatim from AppSession (#7 step 3). */
object ShotPose {
    /**
     * `specimen` (#76): fixed composition for headless measurement. Noon light, zoom 6, one ant and one
     * ladybug at fixed world points around the camera centre. Returns true when the sim must start paused
     * so the composition stays frozen. `specimenCritter=beetle` (#81) swaps the ladybug for a beetle at the same spot. `specimen-night` (#83) is the same composition at night. `specimenCaste=soldier` (#103) puts a soldier on the ant spot. `specimenRival=1` (#109) puts a colony-1 worker on the ant spot. Both at once (#128) combine: caste picks the soldier body, rival picks colony 1, so the spot gets colony 1's soldier. Only runs for these shots; normal runs never reach it.
     */
    const val SPECIMEN_X = 420.0
    const val SPECIMEN_Y = 300.0
    const val SPECIMEN_GAP = 9.0

    /** timeOfDay for each specimen shot (#83). `specimen-night` reuses `shot=night`'s 0.92 (dayBrightness 0). */
    const val SPECIMEN_DAY = 0.45
    const val SPECIMEN_NIGHT = 0.92

    fun apply(
        shot: String?,
        world: World,
        camera: CameraState,
        critter: InsectKind = InsectKind.LADYBUG,
        caste: AntKind = AntKind.WORKER,
        specimenRival: Boolean = false,
    ): Boolean {
        when (shot) {
            "specimen" -> return specimen(world, camera, critter, SPECIMEN_DAY, caste, specimenRival)
            "specimen-night" -> return specimen(world, camera, critter, SPECIMEN_NIGHT, caste, specimenRival)
            "nest-full" -> {
                world.age = (world.dayLength * 0.45).toInt()
                world.timeOfDay = 0.45
                val c0 = world.colonies.firstOrNull()
                if (c0 != null) {
                    while (c0.nest.extraChambers < SimConfig.nest.maxExtraChambers && c0.nest.growStage()) {
                        // grow to maxExtraChambers for #149 C1 cutaway verification
                    }
                }
                return true
            }
        }
        when (shot) {
            "day" -> {
                world.age = (world.dayLength * 0.45).toInt()
                world.timeOfDay = 0.45
            }
            "night" -> {
                world.age = (world.dayLength * 0.92).toInt()
                world.timeOfDay = (world.age % world.dayLength).toDouble() / world.dayLength.toDouble()
            }
            "rain" -> {
                world.age = (world.dayLength * 0.45).toInt()
                world.timeOfDay = 0.45
                world.raining = true
                world.rainTimer = 100000
            }
            "ant" -> {
                world.age = (world.dayLength * 0.45).toInt()
                world.timeOfDay = 0.45
                camera.zoom = 6.0
            }
            else -> Unit
        }
        return false
    }

    /**
     * Shared specimen composition (#76, #83); only [dayFraction] differs between day and night. Returns true (start paused).
     * [caste] (#103 `specimenCaste=soldier`): the ant on the spot is colony 0's first soldier instead of its first worker,
     * same position and facing. It keeps its own sizeVar (the soldier body proportions are not touched) and takes the
     * worker's forageSeed and last step so the gait pose is the same. [AntKind.WORKER] is the old path, unchanged.
     * [rival] (#109 `specimenRival=1`): the ant on the spot is the first colony-1 worker instead of a colony-0 ant,
     * same position, pose, size and gait, so the 84-rim masks apply unchanged. Needs two colonies (AppSession forces it).
     * Both at once (#128): a combination, not a choice. [caste] picks the soldier body and [rival] picks colony 1,
     * so the ant on the spot is colony 1's first soldier. It keeps its own sizeVar and takes the colony-0 specimen
     * ant's forageSeed and last step, the same gait rule as the colony-0 soldier.
     */
    private fun specimen(world: World, camera: CameraState, critter: InsectKind, dayFraction: Double, caste: AntKind, rival: Boolean): Boolean {
        world.age = (world.dayLength * dayFraction).toInt()
        world.timeOfDay = if (dayFraction == SPECIMEN_DAY) SPECIMEN_DAY
            else (world.age % world.dayLength).toDouble() / world.dayLength.toDouble()
        world.raining = false
        camera.x = SPECIMEN_X
        camera.y = SPECIMEN_Y
        camera.zoom = 6.0
        val own = world.ants.firstOrNull { it.location == AntPlace.WORLD } ?: world.ants.firstOrNull()
        // #128: both parameters combine. Rival chooses the colony; caste chooses worker vs soldier inside that colony.
        val colonyAnts = if (rival) world.colonies.getOrNull(1)?.ants.orEmpty() else world.ants
        val pool = if (caste == AntKind.SOLDIER) colonyAnts.filter { it.type == AntKind.SOLDIER } else if (rival) colonyAnts.filter { it.type == AntKind.WORKER } else colonyAnts
        val picked = pool.firstOrNull { it.location == AntPlace.WORLD } ?: pool.firstOrNull()
        val ant = when {
            rival -> picked
            caste == AntKind.SOLDIER -> picked ?: own
            else -> own
        }
        if (caste == AntKind.SOLDIER && ant != null && own != null && ant !== own) {
            ant.forageSeed = own.forageSeed
            ant.lastX = own.lastX
            ant.lastY = own.lastY
        }
        if (ant != null) {
            ant.location = AntPlace.WORLD
            ant.x = SPECIMEN_X - SPECIMEN_GAP
            ant.y = SPECIMEN_Y
            ant.angle = 0.0
        }
        if (rival && caste != AntKind.SOLDIER && ant != null && own != null) {
            // The renderer takes size from sizeVar and the gait pose from forageSeed and the last step; copy them so
            // the rival is the same mesh at the same size and pose as the colony-0 ant (the 84-rim masks then apply).
            ant.sizeVar = own.sizeVar
            ant.forageSeed = own.forageSeed
            ant.lastX = own.lastX
            ant.lastY = own.lastY
        }
        val bug = Insect(SPECIMEN_X + SPECIMEN_GAP, SPECIMEN_Y, critter)
        bug.angle = kotlin.math.PI
        world.insects.add(bug)
        return true
    }
}

/** Analyse panel lines from the sim observer. Moved verbatim from AppSession (#7 step 3). */
fun buildAnalyseLines(world: World): List<AnalyseLine> {
    val lines = ArrayList<AnalyseLine>()
    val suggestions = world.observer.analyze()
    if (suggestions.isEmpty()) {
        lines += AnalyseLine("empty", null, false, "", null, 0.0)
    }
    for (s in suggestions) {
        lines += AnalyseLine(s.id, s.severity, false, "${s.severity} | ${s.metric}: ${s.suggestion}", null, 0.0)
        lines += AnalyseLine(s.id, null, true, s.effect, null, 0.0)
        for (a in s.actions) {
            lines += AnalyseLine(null, null, false, a.label, a.path, a.to)
        }
    }
    return lines
}

/** Tuner overrides (`ov:<path>` settings) applied to [SimConfig]. */
class TunerOverrides {
    val values = HashMap<String, Double>()

    /** Applies saved `ov:` keys; unknown paths from older settings files are skipped. */
    fun load(saved: Map<String, String>) {
        for ((key, value) in saved) {
            if (!key.startsWith("ov:")) continue
            val number = value.toDoubleOrNull() ?: continue
            try {
                SimConfig.setNumber(key.removePrefix("ov:"), number)
                values[key.removePrefix("ov:")] = number
            } catch (_: Throwable) {
                // unknown path from an older settings file
            }
        }
    }

    /** @return false when [path] is not a tunable number. */
    fun set(path: String, value: Double): Boolean = try {
        SimConfig.setNumber(path, value)
        values[path] = value
        true
    } catch (_: Throwable) {
        false
    }

    fun reset() {
        values.clear()
        SimConfig.resetTunables()
    }
}

/** Frames-per-second over 1 s windows of game time. */
class FpsCounter {
    private var frames: Int = 0
    private var stamp: Double = 0.0
    var shown: Int = 0
        private set

    /** Counts one frame at [now]; returns true when a new 1 s value was published. */
    fun frame(now: Double): Boolean {
        frames++
        if (stamp == 0.0) stamp = now
        if (now - stamp >= 1.0) {
            shown = frames
            frames = 0
            stamp = now
            return true
        }
        return false
    }
}
