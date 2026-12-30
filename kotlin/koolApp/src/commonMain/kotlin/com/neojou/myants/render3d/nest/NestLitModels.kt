package com.neojou.myants.render3d.nest

import com.neojou.myants.render3d.WorldPalette
import com.neojou.myants.render3d.actors.AntMesh
import com.neojou.myants.render3d.actors.loadGlbOrFallback
import com.neojou.myants.render3d.actors.parseGltfMerged
import com.neojou.myants.sim.BroodStage
import de.fabmax.kool.math.MutableMat4f
import de.fabmax.kool.math.Vec3f
import de.fabmax.kool.math.rad
import de.fabmax.kool.modules.ksl.KslPbrShader
import de.fabmax.kool.modules.ksl.KslUnlitShader
import de.fabmax.kool.modules.ksl.blocks.ColorSpaceConversion
import de.fabmax.kool.pipeline.BlendMode
import de.fabmax.kool.pipeline.CullMethod
import de.fabmax.kool.pipeline.DepthCompareOp
import de.fabmax.kool.pipeline.shading.AlphaMode
import de.fabmax.kool.scene.InstanceLayouts
import de.fabmax.kool.scene.Mesh
import de.fabmax.kool.scene.MeshInstanceList
import de.fabmax.kool.scene.Node
import de.fabmax.kool.scene.Scene
import de.fabmax.kool.scene.VertexLayouts
import de.fabmax.kool.scene.addMesh
import de.fabmax.kool.util.Color
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/**
 * #148 / #149: lit glTF models in the nest cutaway's own present scene.
 *
 * Includes the queen and brood (#148) and the dynamic cutaway modules (#149:
 * chamber rim, tunnel segment, chamber floor). Each asset loads on its own through
 * [loadGlbOrFallback]. Until it is loaded, or when it is missing or broken, that kind
 * keeps the flattened-sphere marks drawn by [NestCutaway]; the other kinds are not affected.
 *
 * Lighting follows the Artist spec §6 and is fixed (the cutaway does not follow day and night).
 * Directions below are "from the surface toward the light". kool's directional light stores the
 * direction the light travels, and its shader negates it again, so the travel direction is the
 * negated toward-light vector.
 */
internal object NestLitModels {
    const val QUEEN_PATH = "models/ants/queen.glb"
    const val EGG_PATH = "models/brood/egg.glb"
    const val LARVA_PATH = "models/brood/larva.glb"
    const val PUPA_PATH = "models/brood/pupa.glb"

    const val CHAMBER_RIM_PATH = "models/nest/chamber_rim.glb"
    const val TUNNEL_SEG_PATH = "models/nest/tunnel_seg.glb"
    const val CHAMBER_FLOOR_PATH = "models/nest/chamber_floor.glb"

    const val CHAMBER_RIM_Z = 0.35f
    const val TUNNEL_SEG_Z = 0.38f
    const val CHAMBER_FLOOR_Z = 0.40f

    /** Queen instance z, between the two old queen marks (0.68 and 0.72). */
    const val QUEEN_Z = 0.70f
    const val BROOD_Z = 0.6f
    const val QUEEN_LENGTH = 34f

    /**
     * Depth is squashed so the lit models stay inside their own z band: cutaway modules <= 0.45,
     * brood 0.6 and queen 0.70 are 0.10 apart, and nest ants start at 0.78. Orthographic projection,
     * so the outline is unchanged; the authored normals are kept, so the shading keeps its curvature.
     */
    const val DEPTH_SQUASH = 0.004f

    val keyTowardLight = Vec3f(-0.40f, 0.55f, 0.73f)
    val fillTowardLight = Vec3f(0.55f, -0.25f, 0.80f)
    // kool's KslPbrShader divides directional diffuse radiance by PI, while uniformAmbientLight
    // is applied directly. Scaling the Artist spec §6 Lambert weights (0.40 / 0.11) by PI keeps
    // the rendered diffuse contribution aligned with the 0.62 ambient level.
    val keyColor = Color(1.00f, 0.96f, 0.90f, 1f)
    const val KEY_STRENGTH = 1.26f
    val fillColor = Color(0.95f, 0.93f, 0.92f, 1f)
    const val FILL_STRENGTH = 0.35f
    val ambient = Color(1.00f * 0.62f, 0.98f * 0.62f, 0.95f * 0.62f, 1f)

    class Slot(
        val path: String,
        val label: String,
        val roughness: Float,
        capacity: Int = 512,
        val depthTested: Boolean = true,
        val shaded: Boolean = true,
    ) {
        val instances = MeshInstanceList(InstanceLayouts.ModelMatColor, capacity)
        var mesh: Mesh<VertexLayouts.PositionNormal>? = null
        var loaded = false
        var loadStarted = false
    }

    val chamberRim = Slot(CHAMBER_RIM_PATH, "chamber rim", 0.95f, capacity = 64, depthTested = false, shaded = true)
    val tunnelSeg = Slot(TUNNEL_SEG_PATH, "tunnel seg", 0.95f, capacity = 4096, depthTested = false, shaded = false)
    val chamberFloor = Slot(CHAMBER_FLOOR_PATH, "chamber floor", 0.95f, capacity = 64, depthTested = false, shaded = false)

    val queen = Slot(QUEEN_PATH, "queen", 0.55f)
    val egg = Slot(EGG_PATH, "egg", 0.55f)
    val larva = Slot(LARVA_PATH, "larva", 0.75f)
    val pupa = Slot(PUPA_PATH, "pupa", 0.65f)

    private val cutawaySlots = listOf(chamberRim, tunnelSeg, chamberFloor)
    private val broodSlots = listOf(egg, larva, pupa)
    private val slots = cutawaySlots + broodSlots + queen
    private var lightsAdded = false

    fun broodSlot(stage: BroodStage): Slot = when (stage) {
        BroodStage.EGG -> egg
        BroodStage.LARVA -> larva
        BroodStage.PUPA -> pupa
    }

    fun broodColor(stage: BroodStage): Color = WorldPalette.brood3d(stage)

    private fun ensureLights(scene: Scene) {
        if (lightsAdded) return
        lightsAdded = true
        // Remove kool's default top-right directional light before installing the §6 lights.
        scene.lighting.clear()
        scene.lighting.maxNumberOfLights = maxOf(scene.lighting.maxNumberOfLights, 2)
        scene.lighting.addDirectionalLight {
            setup(Vec3f(-keyTowardLight.x, -keyTowardLight.y, -keyTowardLight.z).normed())
            setColor(keyColor, KEY_STRENGTH)
        }
        scene.lighting.addDirectionalLight {
            setup(Vec3f(-fillTowardLight.x, -fillTowardLight.y, -fillTowardLight.z).normed())
            setColor(fillColor, FILL_STRENGTH)
        }
    }

    private fun startLoad(scope: CoroutineScope, slot: Slot) {
        if (slot.loadStarted) return
        slot.loadStarted = true
        scope.launch { load(slot) }
    }

    /** Adds one cutaway module mesh in painter order and starts loading it (#149). */
    fun mountCutawaySlot(scene: Scene, node: Node, scope: CoroutineScope, slot: Slot) {
        ensureLights(scene)
        startLoad(scope, slot)
        addMeshFor(node, slot)
    }

    /** Adds the three brood meshes to [node] (hidden until loaded) and starts loading brood + queen. */
    fun mountBroodMeshes(scene: Scene, node: Node, scope: CoroutineScope) {
        ensureLights(scene)
        for (slot in broodSlots + queen) {
            startLoad(scope, slot)
        }
        for (slot in broodSlots) addMeshFor(node, slot)
    }

    /** Adds the queen mesh after the queen fallback spheres, so it sits between brood and nest ants. */
    fun mountQueenMesh(node: Node) {
        addMeshFor(node, queen)
    }

    private fun addMeshFor(node: Node, slot: Slot) {
        if (slot.mesh != null) return
        val mesh = node.addMesh(VertexLayouts.PositionNormal, instances = slot.instances) {
            isFrustumChecked = false
            shader = if (slot.shaded) lit(slot.roughness, slot.depthTested) else flatCutaway()
        }
        mesh.isVisible = false
        slot.mesh = mesh
        pending.remove(slot)?.let {
            mesh.uploadSquashed(it)
            slot.loaded = true
        }
    }

    private val pending = HashMap<Slot, AntMesh>()

    private suspend fun load(slot: Slot) {
        val parsed = loadGlbOrFallback(slot.path, slot.label, "flattened spheres", parse = ::parseGltfMerged) ?: return
        val mesh = slot.mesh
        if (mesh != null) {
            mesh.uploadSquashed(parsed)
            slot.loaded = true
        } else {
            pending[slot] = parsed
        }
    }

    fun beginFrame() {
        for (slot in slots) slot.instances.clear()
    }

    fun endFrame() {
        for (slot in slots) slot.mesh?.isVisible = slot.loaded && slot.instances.numInstances > 0
    }

    private val mat = MutableMat4f()

    fun put(slot: Slot, sx: Float, sy: Float, z: Float, size: Float, color: Color, rotRad: Float) {
        if (size <= 0f) return
        mat.setIdentity().translate(sx, -sy, z).rotate(rotRad.rad, Vec3f.Z_AXIS).scale(size)
        slot.instances.addInstance {
            set(InstanceLayouts.ModelMatColor.modelMat, mat)
            set(InstanceLayouts.ModelMatColor.color, color)
        }
    }
}

/** Uploads a merged glb with its depth squashed and its authored normals kept. */
private fun Mesh<VertexLayouts.PositionNormal>.uploadSquashed(part: AntMesh) {
    generate {
        var i = 0
        while (i < part.positions.size) {
            vertex(
                Vec3f(part.positions[i], part.positions[i + 1], part.positions[i + 2] * NestLitModels.DEPTH_SQUASH),
                Vec3f(part.normals[i], part.normals[i + 1], part.normals[i + 2]),
            )
            i += 3
        }
        var t = 0
        while (t < part.indices.size) {
            addTriIndices(part.indices[t], part.indices[t + 1], part.indices[t + 2])
            t += 3
        }
    }
}

private fun flatCutaway() = KslUnlitShader {
    vertices { instancedModelMatrix(InstanceLayouts.ModelMatColor.modelMat) }
    color { instanceColor(InstanceLayouts.ModelMatColor.color) }
    colorSpaceConversion = ColorSpaceConversion.LinearToSrgb()
    alphaMode = AlphaMode.Opaque
    pipeline {
        blendMode = BlendMode.DISABLED
        cullMethod = CullMethod.CULL_BACK_FACES
        depthTest = DepthCompareOp.ALWAYS
        isWriteDepth = false
    }
}

private fun lit(roughness: Float, depthTested: Boolean) = KslPbrShader {
    vertices { instancedModelMatrix(InstanceLayouts.ModelMatColor.modelMat) }
    color { instanceColor(InstanceLayouts.ModelMatColor.color) }
    roughness(roughness)
    metallic(0f)
    lighting { uniformAmbientLight(NestLitModels.ambient) }
    colorSpaceConversion = ColorSpaceConversion.LinearToSrgb()
    alphaMode = AlphaMode.Opaque
    pipeline {
        blendMode = BlendMode.DISABLED
        cullMethod = CullMethod.CULL_BACK_FACES
        depthTest = if (depthTested) DepthCompareOp.LESS_EQUAL else DepthCompareOp.ALWAYS
        isWriteDepth = depthTested
    }
}
