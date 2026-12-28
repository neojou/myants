"""PBR material tables for the outdoor .glb files.

baseColor matches the color the game paints on each mesh at runtime
(WorldPalette / critterTint in koolApp/.../render3d). The game still
ignores these materials and tints by instance color; they exist so the
file looks right in any glTF viewer. Keep both sides in sync.

Each list is indexed like the builder's material ids: 0 body, 1 eye, 2 mark.
"""


def pbr(name, rgb, roughness, metallic=0.0):
    return {
        "name": name,
        "pbrMetallicRoughness": {
            "baseColorFactor": [rgb[0], rgb[1], rgb[2], 1.0],
            "metallicFactor": metallic,
            "roughnessFactor": roughness,
        },
    }


EYE = (0.05, 0.04, 0.04)

# file path under koolApp/assets/models -> material list
ANT = [  # WorldPalette.antChitin / antEye / antJaw; chitin and jaw use CHITIN_ROUGHNESS (#79)
    pbr("chitin", (0.036, 0.036, 0.039), 1.0),
    pbr("eye", (0.015, 0.015, 0.02), 0.12, 0.02),
    pbr("mandible", (0.16, 0.12, 0.09), 1.0),
]

MATERIALS = {
    "ants/worker_black.glb": ANT,
    "ants/soldier.glb": ANT,
    "food/sugar.glb": [pbr("sugar", (1.0, 0.84, 0.2), 0.35)],           # WorldPalette.sugar3d
    "food/protein.glb": [pbr("protein", (0.8, 0.25, 0.22), 0.7)],       # WorldPalette.protein3d
    "nature/pebble.glb": [pbr("pebble", (0.35, 0.33, 0.3), 0.9)],       # WorldPalette.pebble
    "nature/leaf.glb": [pbr("leaf", (0.45, 0.32, 0.12), 0.8)],          # WorldPalette.leaf
    "nature/clock_stone.glb": [pbr("clock_stone", (0.50, 0.45, 0.38), 0.85)],  # WorldPalette.clockStone
    "nature/clover_tuft.glb": [pbr("clover", (0.11, 0.32, 0.15), 0.70)],      # WorldPalette.simGrass / LEAF_ROUGHNESS (#75)
    "nature/clover_flower.glb": [pbr("clover_flower", (0.95, 0.95, 0.95), 0.85)],  # WorldPalette.petalWhite / PETAL_ROUGHNESS (#75)
    # critterTint(kind): body, eye, mark
    "insects/prey.glb": [pbr("body", (0.35, 0.7, 0.3), 0.55), pbr("eye", EYE, 0.15), pbr("mark", (0.35, 0.7, 0.3), 0.55)],
    "insects/predator.glb": [pbr("body", (0.45, 0.25, 0.55), 0.5), pbr("eye", EYE, 0.15), pbr("mark", (0.45, 0.25, 0.55), 0.5)],
    "insects/spider.glb": [pbr("body", (0.35, 0.35, 0.38), 0.6), pbr("eye", EYE, 0.15), pbr("mark", (0.35, 0.35, 0.38), 0.6)],
    "insects/ladybug.glb": [pbr("shell", (1.0, 0.02, 0.02), 0.3), pbr("eye", EYE, 0.15), pbr("spot", (0.012, 0.008, 0.008), 1.0)],  # spot: WorldPalette.ladybugSpot / CHITIN_ROUGHNESS (#79)
    "insects/beetle.glb": [pbr("chitin", (0.08, 0.06, 0.05), 1.0)],    # critterTint(BEETLE).body, CHITIN_ROUGHNESS (#81)
    # #148 nest cutaway: queen and brood. Runtime colours come from WorldPalette.
    "ants/queen.glb": [pbr("queen_chitin", (0.72, 0.45, 0.18), 0.55)],  # WorldPalette.queen
    "brood/egg.glb": [pbr("egg", (0.92, 0.90, 0.82), 0.55)],            # WorldPalette.egg3d
    "brood/larva.glb": [pbr("larva", (0.85, 0.72, 0.32), 0.75)],        # WorldPalette.larva3d
    "brood/pupa.glb": [pbr("pupa", (0.70, 0.50, 0.28), 0.65)],          # WorldPalette.pupa3d
    # #149 outdoor nest entrance and right-side cutaway modules. Runtime colours come from WorldPalette.
    "nature/nest_entrance.glb": [pbr("nest_entrance", (0.18, 0.12, 0.09), 0.95)],          # WorldPalette.nestSoilDeep
    "nest/chamber_rim.glb": [pbr("nest_chamber_rim", (0.64, 0.49, 0.36), 0.95)],           # WorldPalette.nestChamberRim
    "nest/tunnel_seg.glb": [pbr("nest_tunnel", (0.13, 0.09, 0.065), 0.95)],                # WorldPalette.nestTunnel
    "nest/chamber_floor.glb": [pbr("nest_chamber", (0.09, 0.06, 0.045), 0.95)],            # WorldPalette.nestChamber
}
