package com.neojou.myants.session

import com.neojou.myants.AppSession
import com.neojou.myants.LaunchConfig
import com.neojou.myants.parseLaunch
import com.neojou.myants.sim.AntKind
import com.neojou.myants.sim.AntPlace
import com.neojou.myants.sim.InsectKind
import com.neojou.myants.sim.Rng
import com.neojou.myants.sim.SimConfig
import com.neojou.myants.sim.World
import java.nio.file.Files
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** #103: `specimenCaste=soldier` puts a soldier on the worker's spot; without it the composition is the old one. */
class ShotPoseSpecimenSoldierTest {
    private fun world(seed: Int = 12345): World {
        Rng.seed(seed)
        SimConfig.colonyCount = 1
        return World()
    }

    @AfterTest
    fun tearDown() = SimConfig.resetTunables()

    /** Everything a specimen frame is made of: camera, light, every ant's pose, every insect. */
    private fun snap(shot: String, caste: AntKind? = null): List<Any> {
        val w = world()
        val cam = CameraState()
        val paused = if (caste == null) ShotPose.apply(shot, w, cam) else ShotPose.apply(shot, w, cam, InsectKind.LADYBUG, caste)
        return listOf(paused, cam.x, cam.y, cam.zoom, w.timeOfDay, w.age, w.raining) +
            w.ants.map { listOf(it.type, it.x, it.y, it.angle, it.location, it.sizeVar, it.forageSeed, it.lastX, it.lastY) } +
            w.insects.map { listOf(it.type, it.x, it.y, it.angle) }
    }

    private fun onSpot(w: World) = w.ants.filter {
        it.location == AntPlace.WORLD && it.x == ShotPose.SPECIMEN_X - ShotPose.SPECIMEN_GAP && it.y == ShotPose.SPECIMEN_Y
    }

    @Test
    fun noCasteOrWorkerCasteKeepsTheOldCompositionExactly() {
        for (shot in listOf("specimen", "specimen-night")) {
            val old = snap(shot)
            assertEquals(old, snap(shot, AntKind.WORKER), shot)
        }
    }

    @Test
    fun soldierTakesTheWorkerSpotWithSamePoseSeedAndCamera() {
        val workerWorld = world(); val workerCam = CameraState()
        ShotPose.apply("specimen", workerWorld, workerCam)
        val worker = onSpot(workerWorld).single()
        assertEquals(AntKind.WORKER, worker.type)

        val w = world(); val cam = CameraState()
        assertTrue(ShotPose.apply("specimen", w, cam, InsectKind.LADYBUG, AntKind.SOLDIER))
        val soldier = onSpot(w).single()
        assertEquals(AntKind.SOLDIER, soldier.type)
        assertEquals(worker.x, soldier.x); assertEquals(worker.y, soldier.y); assertEquals(worker.angle, soldier.angle)
        assertEquals(AntPlace.WORLD, soldier.location)
        assertEquals(listOf(workerCam.x, workerCam.y, workerCam.zoom), listOf(cam.x, cam.y, cam.zoom))
        assertEquals(workerWorld.timeOfDay, w.timeOfDay)
        // same gait pose as the worker had (renderer picks it from forageSeed and the last step)
        assertEquals(worker.forageSeed, soldier.forageSeed)
        assertEquals(listOf(worker.lastX, worker.lastY), listOf(soldier.lastX, soldier.lastY))
        // the ladybug is where it always is
        val bug = w.insects.single()
        val oldBug = workerWorld.insects.single()
        assertEquals(listOf(oldBug.x, oldBug.y, oldBug.angle), listOf(bug.x, bug.y, bug.angle))
    }

    @Test
    fun soldierKeepsItsOwnSizeAndNoWorkerIsLeftOnTheSpot() {
        val w = world()
        val natural = w.ants.first { it.type == AntKind.SOLDIER }.sizeVar
        ShotPose.apply("specimen", w, CameraState(), InsectKind.LADYBUG, AntKind.SOLDIER)
        assertEquals(natural, onSpot(w).single().sizeVar)
        assertTrue(w.ants.filter { it.type == AntKind.WORKER }.none { it.location == AntPlace.WORLD })
        assertEquals(world().ants.size, w.ants.size) // nothing spawned or removed
    }

    @Test
    fun soldierNightIsTheSameSpotAtNightAndReproducible() {
        val day = world(); ShotPose.apply("specimen", day, CameraState(), InsectKind.LADYBUG, AntKind.SOLDIER)
        val night = world(); val cam = CameraState()
        assertTrue(ShotPose.apply("specimen-night", night, cam, InsectKind.LADYBUG, AntKind.SOLDIER))
        assertEquals(0.92, night.timeOfDay, 0.005)
        assertFalse(night.raining)
        val d = onSpot(day).single(); val n = onSpot(night).single()
        assertEquals(AntKind.SOLDIER, n.type)
        assertEquals(listOf(d.x, d.y, d.angle), listOf(n.x, n.y, n.angle))
        assertEquals(snap("specimen-night", AntKind.SOLDIER), snap("specimen-night", AntKind.SOLDIER))
        assertNotEquals(snap("specimen-night"), snap("specimen-night", AntKind.SOLDIER))
    }

    @Test
    fun casteIsIgnoredOutsideSpecimenShots() {
        for (s in listOf(null, "day", "night", "rain", "ant")) {
            val a = world(); val b = world()
            ShotPose.apply(s, a, CameraState())
            ShotPose.apply(s, b, CameraState(), InsectKind.LADYBUG, AntKind.SOLDIER)
            assertEquals(a.ants.map { listOf(it.x, it.y, it.location) }, b.ants.map { listOf(it.x, it.y, it.location) }, s)
        }
    }

    @Test
    fun specimenCasteParsesOnlyKnownNames() {
        assertNull(parseLaunch(emptyList()).specimenCaste)
        assertEquals(AntKind.SOLDIER, parseLaunch(listOf("specimenCaste=soldier")).specimenCaste)
        assertEquals(AntKind.SOLDIER, parseLaunch(listOf("--specimen-caste=SOLDIER")).specimenCaste)
        assertEquals(AntKind.WORKER, parseLaunch(listOf("specimenCaste=worker")).specimenCaste)
        assertNull(parseLaunch(listOf("specimenCaste=queen")).specimenCaste)
        assertNull(parseLaunch(listOf("specimenCaste=")).specimenCaste)
    }

    /**
     * `parseLaunch` and `ShotPose.apply` are tested above; this goes through `AppSession`'s constructor
     * so a missing `specimenCaste` hand-off still fails (QE review 6153894299).
     */
    @Test
    fun appSessionWiresSpecimenCasteOntoTheSpot() {
        val oldHome = System.getProperty("user.home")
        val home = Files.createTempDirectory("myants-home").toFile()
        try {
            System.setProperty("user.home", home.absolutePath)
            val fromTokens = AppSession(parseLaunch(listOf("seed=12345", "colonies=1", "shot=specimen", "specimenCaste=soldier")))
            val soldier = onSpot(fromTokens.world).single()
            assertEquals(AntKind.SOLDIER, soldier.type)
            assertEquals(ShotPose.SPECIMEN_X - ShotPose.SPECIMEN_GAP, soldier.x)
            assertEquals(ShotPose.SPECIMEN_Y, soldier.y)
            assertTrue(fromTokens.paused)

            val noParam = AppSession(LaunchConfig(seed = 12345, colonies = 1, shot = "specimen"))
            assertEquals(AntKind.WORKER, onSpot(noParam.world).single().type)

            val night = AppSession(parseLaunch(listOf("--specimen-caste=soldier", "shot=specimen-night", "seed=12345", "colonies=1")))
            assertEquals(AntKind.SOLDIER, onSpot(night.world).single().type)
            assertEquals(0.92, night.world.timeOfDay, 0.005)
        } finally {
            System.setProperty("user.home", oldHome)
            home.deleteRecursively()
        }
    }
}
