package com.neojou.myants.session

import com.neojou.myants.AppSession
import com.neojou.myants.parseLaunch
import com.neojou.myants.sim.Ant
import com.neojou.myants.sim.AntKind
import com.neojou.myants.sim.AntPlace
import com.neojou.myants.sim.SimConfig
import java.nio.file.Files
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * #128: `specimenCaste=soldier` and `specimenRival=1` together are a combination, not a choice.
 * Caste picks the soldier body; rival picks the colony-1 faction. The ant on the spot is colony 1's first soldier.
 * Browser query tokens and desktop CLI tokens (`--`) both go through `parseLaunch`, then `AppSession`.
 */
class ShotPoseSpecimenComboTest {
    @AfterTest
    fun tearDown() = SimConfig.resetTunables()

    private fun allAnts(s: AppSession): List<Ant> = s.world.colonies.flatMap { it.ants }

    private fun onSpot(s: AppSession): List<Ant> = allAnts(s).filter {
        it.location == AntPlace.WORLD &&
            it.x == ShotPose.SPECIMEN_X - ShotPose.SPECIMEN_GAP &&
            it.y == ShotPose.SPECIMEN_Y
    }

    private fun withHome(block: () -> Unit) {
        val oldHome = System.getProperty("user.home")
        val home = Files.createTempDirectory("myants-home").toFile()
        try {
            System.setProperty("user.home", home.absolutePath)
            block()
        } finally {
            System.setProperty("user.home", oldHome)
            home.deleteRecursively()
        }
    }

    private fun assertComboIsRivalSoldier(tokens: List<String>, label: String) {
        val launch = parseLaunch(tokens)
        assertEquals(AntKind.SOLDIER, launch.specimenCaste, "$label: caste parsed")
        assertTrue(launch.specimenRival, "$label: rival parsed")
        val s = AppSession(launch)
        assertEquals(2, s.colonies, "$label: rival specimen forces two colonies")
        val spot = onSpot(s)
        assertEquals(1, spot.size, "$label: one ant on the spot")
        val ant = spot.single()
        assertEquals(1, ant.colony.id, "$label: rival faction")
        assertEquals(AntKind.SOLDIER, ant.type, "$label: soldier caste")
        assertEquals(0.0, ant.angle, "$label: facing 0")

        // Soldier keeps its own sizeVar. Gait (forageSeed and last step) is copied from the colony-0 specimen ant,
        // the same rule the colony-0 soldier uses, so the leg pose matches.
        val colony1Soldier = s.world.colonies[1].ants.first { it.type == AntKind.SOLDIER }
        assertTrue(ant === colony1Soldier, "$label: the spot ant is colony 1's first soldier")
        val own = s.world.ants.firstOrNull { it.location == AntPlace.WORLD } ?: s.world.ants.first()
        // `own` is only the gait source when it is not the spot ant. If the colony-0 ant was moved onto the spot it would be `own`.
        // The default specimen ant is the colony-0 ant chosen before the soldier swap; after the swap that ant stays in the nest.
        val gaitSource = s.world.ants.firstOrNull { it.location != AntPlace.WORLD } ?: own
        assertEquals(gaitSource.forageSeed, ant.forageSeed, "$label: gait seed copied from colony 0")
    }

    @Test
    fun browserQueryComboPutsColonyOneSoldierOnTheSpot() = withHome {
        assertComboIsRivalSoldier(
            listOf("seed=12345", "shot=specimen", "specimenCaste=soldier", "specimenRival=1"),
            "browser",
        )
    }

    @Test
    fun desktopCliComboPutsColonyOneSoldierOnTheSpot() = withHome {
        assertComboIsRivalSoldier(
            listOf("--seed=12345", "--shot=specimen", "--specimen-caste=soldier", "--specimen-rival=1"),
            "desktop",
        )
    }

    @Test
    fun comboNightIsTheSameSpotAtNight() = withHome {
        val s = AppSession(parseLaunch(listOf("seed=12345", "shot=specimen-night", "specimenCaste=soldier", "specimenRival=1")))
        val ant = onSpot(s).single()
        assertEquals(1, ant.colony.id)
        assertEquals(AntKind.SOLDIER, ant.type)
        assertEquals(0.92, s.world.timeOfDay, 0.005)
    }

    @Test
    fun singleFlagsStillPickOnlyTheirOwnComposition() = withHome {
        val soldier = AppSession(parseLaunch(listOf("seed=12345", "colonies=1", "shot=specimen", "specimenCaste=soldier")))
        val soldierAnt = onSpot(soldier).single()
        assertEquals(0, soldierAnt.colony.id)
        assertEquals(AntKind.SOLDIER, soldierAnt.type)

        val rival = AppSession(parseLaunch(listOf("seed=12345", "shot=specimen", "specimenRival=1")))
        val rivalAnt = onSpot(rival).single()
        assertEquals(1, rivalAnt.colony.id)
        assertEquals(AntKind.WORKER, rivalAnt.type)

        val plain = AppSession(parseLaunch(listOf("seed=12345", "colonies=1", "shot=specimen")))
        val plainAnt = onSpot(plain).single()
        assertEquals(0, plainAnt.colony.id)
        assertEquals(AntKind.WORKER, plainAnt.type)
    }
}
