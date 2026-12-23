package com.neojou.myants.ui

import com.neojou.myants.sim.InsectKind
import java.io.File
import java.security.MessageDigest
import javax.imageio.ImageIO
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * #67: the Traditional Chinese Inspect name of the beetle is 「鍬形蟲」, and the CJK atlas
 * gains 「鍬」 (U+936C) without changing any of the 656 glyphs that were already there.
 */
class KuwagataGlyphTest {
    private val fontDir: File = listOf(
        File("src/commonMain/resources/fonts"),
        File("koolApp/src/commonMain/resources/fonts"),
    ).first { it.isDirectory }

    private val glyphPattern = Regex("""\{"cd":(\d+),"adv":[^}]*\}""")

    private fun atlasGlyphs(): Map<Int, String> {
        val json = File(fontDir, "noto-sans-cjk.json").readText()
        return glyphPattern.findAll(json).associate { it.groupValues[1].toInt() to it.value }
    }

    @Test
    fun beetleNameIsKuwagataInTraditionalChineseOnly() {
        assertEquals("鍬形蟲", InspectCopy.insect(InsectKind.BEETLE, UiLanguage.ZH_TW))
        assertEquals("甲虫", InspectCopy.insect(InsectKind.BEETLE, UiLanguage.JA))
        assertEquals("Käfer", InspectCopy.insect(InsectKind.BEETLE, UiLanguage.DE))
        assertEquals("Beetle", InspectCopy.insect(InsectKind.BEETLE, UiLanguage.EN))
    }

    @Test
    fun atlasContainsKuwagataAndKeepsEveryEarlierGlyph() {
        val glyphs = atlasGlyphs()
        assertTrue(KUWAGATA in glyphs, "atlas is missing U+936C 「鍬」")
        val missing = ORIGINAL_CODE_POINTS.filter { it !in glyphs }
        assertEquals(emptyList(), missing, "original glyphs dropped from the atlas")
        assertEquals(ORIGINAL_CODE_POINTS.size + 1, glyphs.size, "only 「鍬」 should be added")
    }

    @Test
    fun earlierGlyphEntriesAreUnchanged() {
        val glyphs = atlasGlyphs()
        val canon = ORIGINAL_CODE_POINTS.sorted().joinToString("\n") { glyphs[it] ?: "missing $it" }
        val digest = MessageDigest.getInstance("SHA-256").digest(canon.toByteArray())
            .joinToString("") { "%02x".format(it) }
        assertEquals(ORIGINAL_GLYPHS_SHA256, digest, "adv/pB/aB of an original glyph changed")
    }

    @Test
    fun kuwagataGlyphHasInkAndAtlasKeepsItsSize() {
        val entry = atlasGlyphs()[KUWAGATA] ?: error("atlas is missing U+936C 「鍬」")
        val aB = Regex(""""aB":\[(-?\d+),(-?\d+),(-?\d+),(-?\d+)]""").find(entry)!!
            .groupValues.drop(1).map { it.toInt() }
        val img = ImageIO.read(File(fontDir, "noto-sans-cjk.png"))
        assertEquals(2048, img.width)
        assertEquals(415, img.height, "atlas height changed")
        val l = aB[0]; val b = aB[1]; val r = aB[2]; val t = aB[3]
        // yOrigin is bottom: PNG row = height - 1 - aB.top.
        var ink = 0
        for (y in img.height - 1 - t until img.height - b) {
            for (x in l..r) {
                if ((img.getRGB(x, y) ushr 24) != 0) ink++
            }
        }
        assertTrue(ink > 200, "「鍬」 atlas rect $aB is blank (ink=$ink)")
    }

    private companion object {
        const val KUWAGATA = 0x936C

        /** SHA-256 of the 656 original glyph entries (raw JSON, sorted by cd, joined by \n) on main 4ed9cb2. */
        const val ORIGINAL_GLYPHS_SHA256 = "5dc30f74d6ac7dc619b262101725ed9ca65606e8e38fc16bef2267fade8a82d1"

        /** The 656 code points in noto-sans-cjk.json on main 4ed9cb2. */
        val ORIGINAL_CODE_POINTS = listOf(
            32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47,
            48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63,
            64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79,
            80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95,
            96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111,
            112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 183,
            214, 220, 223, 228, 246, 252, 8594, 12289, 12290, 12354, 12356, 12358, 12360, 12363, 12364, 12365,
            12366, 12367, 12369, 12370, 12371, 12372, 12373, 12375, 12377, 12378, 12379, 12383, 12384, 12385, 12387, 12388,
            12389, 12390, 12391, 12392, 12393, 12394, 12395, 12398, 12399, 12400, 12409, 12411, 12414, 12415, 12416, 12418,
            12420, 12424, 12425, 12426, 12427, 12428, 12431, 12434, 12435, 12450, 12451, 12454, 12455, 12456, 12458, 12459,
            12461, 12462, 12463, 12464, 12467, 12469, 12471, 12472, 12473, 12474, 12475, 12479, 12480, 12483, 12486, 12488,
            12491, 12493, 12496, 12497, 12501, 12502, 12503, 12506, 12510, 12511, 12512, 12513, 12514, 12515, 12517, 12519,
            12521, 12522, 12523, 12524, 12525, 12531, 12540, 19968, 19978, 19979, 19981, 19990, 20006, 20013, 20037, 20046,
            20102, 20104, 20154, 20184, 20197, 20241, 20302, 20307, 20313, 20351, 20358, 20363, 20379, 20385, 20445, 20491,
            20497, 20498, 20505, 20516, 20540, 20572, 20581, 20633, 20670, 20677, 20685, 20729, 20805, 20809, 20816, 20840,
            20853, 20856, 20877, 20986, 20998, 21040, 21066, 21069, 21097, 21104, 21106, 21147, 21152, 21161, 21177, 21205,
            21218, 21270, 21305, 21322, 21361, 21365, 21371, 21435, 21443, 21454, 21462, 21482, 21487, 21507, 21512, 21518,
            21521, 21578, 21629, 21697, 21934, 22120, 22196, 22238, 22244, 22294, 22312, 22320, 22343, 22534, 22577, 22580,
            22679, 22686, 22739, 22781, 22810, 22812, 22816, 22823, 22825, 22826, 22899, 22909, 22987, 23041, 23376, 23384,
            23432, 23433, 23450, 23481, 23494, 23519, 23550, 23551, 23565, 23567, 23569, 23601, 23614, 23629, 24033, 24034,
            24035, 24037, 24049, 24067, 24112, 24128, 24171, 24179, 24180, 24188, 24190, 24230, 24310, 24314, 24375, 24418,
            24433, 24441, 24452, 24453, 24456, 24460, 24465, 24467, 24471, 24494, 24517, 24540, 24555, 24613, 24687, 24773,
            24863, 24907, 25014, 25033, 25104, 25110, 25126, 25130, 25136, 25147, 25152, 25165, 25171, 25226, 25260, 25289,
            25313, 25345, 25361, 25366, 25384, 25429, 25448, 25490, 25496, 25504, 25505, 25552, 25644, 25731, 25744, 25802,
            25824, 25836, 25844, 25910, 25915, 25918, 25928, 25955, 25968, 25972, 25973, 25976, 25991, 26009, 26032, 26044,
            26063, 26085, 26089, 26131, 26172, 26178, 26248, 26283, 26356, 26368, 26371, 26377, 26399, 26412, 26512, 26524,
            26579, 26597, 26628, 26696, 26820, 26997, 27169, 27171, 27231, 27298, 27323, 27425, 27490, 27493, 27515, 27599,
            27604, 27683, 27794, 27841, 27931, 27963, 27969, 28040, 28187, 28204, 28210, 28304, 28316, 28961, 29031, 29151,
            29256, 29280, 29289, 29366, 29376, 29494, 29554, 29557, 29575, 29579, 29694, 29922, 29983, 29986, 29987, 29992,
            30002, 30028, 30330, 30332, 30333, 30340, 30410, 30446, 30452, 30456, 30475, 30528, 30693, 30701, 30707, 30772,
            30906, 31034, 31186, 31245, 31309, 31337, 31339, 31354, 31361, 31435, 31561, 31649, 31958, 31975, 32004, 32102,
            32113, 32147, 32160, 32173, 32218, 32233, 32302, 32321, 32380, 32396, 32570, 32622, 32676, 32773, 32791, 32946,
            33021, 33029, 33145, 33258, 33267, 33287, 33391, 33394, 33509, 33609, 33655, 33853, 33865, 33879, 33945, 33988,
            34253, 34411, 34460, 34507, 34523, 34553, 34584, 34718, 34802, 34811, 34909, 34913, 34920, 34928, 34987, 35029,
            35036, 35186, 35201, 35219, 35251, 35264, 35282, 35328, 35336, 35338, 35352, 35373, 35441, 35486, 35501, 35519,
            35531, 35686, 35696, 35703, 35731, 35937, 36000, 36020, 36027, 36039, 36074, 36208, 36229, 36264, 36275, 36305,
            36317, 36319, 36321, 36493, 36556, 36611, 36629, 36817, 36820, 36843, 36861, 36864, 36867, 36895, 36933, 36935,
            36939, 36942, 36973, 36996, 37007, 37117, 37325, 37327, 37329, 37347, 37509, 37749, 37912, 38263, 38272, 38281,
            38283, 38290, 38291, 38334, 38360, 38364, 38450, 38477, 38480, 38512, 38522, 38548, 38568, 38570, 38587, 38598,
            38626, 38627, 38632, 38651, 38656, 38738, 38748, 38752, 38754, 39015, 39135, 39138, 39178, 39180, 39187, 39221,
            39608, 39636, 39640, 39717, 40657, 40658, 40670, 40736, 40801, 40802, 65288, 65289, 65292, 65295, 65307, 65311,
        )
    }
}
