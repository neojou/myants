///|
struct Expect {
  path : String
  nodes : Int32
  meshes : Int32
  materials : Int32
  verts : Int32
  indices : Int32
}

///|
fn expects() -> Array[Expect] {
  [
    {
      path: "ants/soldier.glb",
      nodes: 64,
      meshes: 45,
      materials: 3,
      verts: 2240,
      indices: 12900,
    },
    {
      path: "ants/worker_black.glb",
      nodes: 64,
      meshes: 45,
      materials: 3,
      verts: 2240,
      indices: 12900,
    },
    {
      path: "food/protein.glb",
      nodes: 5,
      meshes: 4,
      materials: 1,
      verts: 80,
      indices: 432,
    },
    {
      path: "food/sugar.glb",
      nodes: 6,
      meshes: 5,
      materials: 1,
      verts: 120,
      indices: 120,
    },
    {
      path: "insects/aphid_green.glb",
      nodes: 45,
      meshes: 30,
      materials: 3,
      verts: 904,
      indices: 5064,
    },
    {
      path: "insects/beetle.glb",
      nodes: 37,
      meshes: 28,
      materials: 1,
      verts: 972,
      indices: 5496,
    },
    {
      path: "insects/ladybug.glb",
      nodes: 33,
      meshes: 24,
      materials: 3,
      verts: 1126,
      indices: 6468,
    },
    {
      path: "insects/predator.glb",
      nodes: 31,
      meshes: 22,
      materials: 3,
      verts: 828,
      indices: 4704,
    },
    {
      path: "insects/prey.glb",
      nodes: 28,
      meshes: 19,
      materials: 3,
      verts: 720,
      indices: 4092,
    },
    {
      path: "insects/spider.glb",
      nodes: 33,
      meshes: 22,
      materials: 3,
      verts: 720,
      indices: 4056,
    },
    {
      path: "nature/clock_stone.glb",
      nodes: 2,
      meshes: 1,
      materials: 1,
      verts: 52,
      indices: 300,
    },
    {
      path: "nature/clover_flower.glb",
      nodes: 2,
      meshes: 1,
      materials: 1,
      verts: 138,
      indices: 138,
    },
    {
      path: "nature/clover_tuft.glb",
      nodes: 2,
      meshes: 1,
      materials: 1,
      verts: 432,
      indices: 432,
    },
    {
      path: "nature/leaf.glb",
      nodes: 2,
      meshes: 1,
      materials: 1,
      verts: 19,
      indices: 45,
    },
    {
      path: "nature/pebble.glb",
      nodes: 2,
      meshes: 1,
      materials: 1,
      verts: 34,
      indices: 192,
    },
  ]
}

///|
fn near(actual : Float, expected : Float) -> Unit raise {
  let eps : Float = 0.00001
  let mut diff = actual - expected
  let zero : Float = 0.0
  if diff < zero {
    diff = zero - diff
  }
  assert_eq(diff <= eps, true)
}

///|
async fn find_root() -> String {
  let candidates = [
    "kotlin/koolApp/assets/models", "../kotlin/koolApp/assets/models", "../../kotlin/koolApp/assets/models",
  ]
  for path in candidates {
    if @fs.exists("\{path}/nature/leaf.glb") {
      return path
    }
  }
  fail("myants glb directory not found")
}

///|
async fn load(root : String, path : String) -> @assets.Document {
  let bytes = @fs.read_binary("\{root}/\{path}")
  @assets.parse_glb(bytes)
}

///|
async test "myants glb counts match an independent inventory" {
  let root = find_root()
  for row in expects() {
    let doc = load(root, row.path)
    assert_eq(doc.node_count(), row.nodes)
    assert_eq(doc.mesh_count(), row.meshes)
    assert_eq(doc.material_count(), row.materials)
    assert_eq(doc.vertex_count(), row.verts)
    assert_eq(doc.index_count(), row.indices)
  }
}

///|
async test "leaf and soldier geometry match the glb buffers" {
  let root = find_root()
  let leaf = load(root, "nature/leaf.glb")
  assert_eq(leaf.node_name(0), "Leaf")
  assert_eq(leaf.node_mesh(0), None)
  assert_eq(leaf.node_child_count(0), 1)
  assert_eq(leaf.node_child(0, 0), 1)
  assert_eq(leaf.node_mesh(1), Some(0))
  assert_eq(leaf.node_rotation(0).approx_eq(@math.Quat::identity()), true)
  assert_eq(leaf.node_scale(0).approx_eq(@math.Vec3::new(1.0, 1.0, 1.0)), true)
  assert_eq(leaf.material_name(0), "leaf")
  near(leaf.material_metallic(0), 0.0)
  near(leaf.material_roughness(0), 0.8)
  assert_eq(
    leaf.material_color(0).approx_eq(@math.Vec4::new(0.45, 0.32, 0.12, 1.0)),
    true,
  )
  let corner = leaf.primitive_vertex(0, 0, 0)
  assert_eq(corner.position.approx_eq(@math.Vec3::new(-0.6, 0.0, 0.0)), true)
  assert_eq(corner.normal.approx_eq(@math.Vec3::new(0.0, 1.0, 0.0)), true)
  assert_eq(leaf.primitive_index(0, 0, 0), 0)
  assert_eq(leaf.primitive_index(0, 0, 1), 2)
  assert_eq(leaf.primitive_index(0, 0, 2), 1)
  let mesh = leaf.instanced_mesh(0, 0, 2)
  assert_eq(mesh.instance_count(), 2)
  assert_eq(mesh.vertex_count(), 19)
  assert_eq(mesh.index_count(), 45)
  let baked = leaf.merged_mesh()
  assert_eq(baked.vertex_count(), leaf.vertex_count())
  assert_eq(baked.index_count(), leaf.index_count())
  assert_eq(baked.vertex(0).position.approx_eq(corner.position), true)
  assert_eq(baked.vertex(0).normal.approx_eq(corner.normal), true)
  assert_eq(baked.vertex(0).color.approx_eq(leaf.material_color(0)), true)
  assert_eq(baked.index(0), 0)
  assert_eq(baked.index(1), 2)
  assert_eq(baked.index(2), 1)
  let soldier = load(root, "ants/soldier.glb")
  assert_eq(soldier.node_name(0), "Ant")
  assert_eq(soldier.node_child_count(0), 5)
  assert_eq(soldier.node_child(0, 0), 1)
  assert_eq(
    soldier
    .node_translation(0)
    .approx_eq(@math.Vec3::new(-0.50959039, 0.001847746, 0.0)),
    true,
  )
  let scale : Float = 0.106559898
  assert_eq(
    soldier.node_scale(0).approx_eq(@math.Vec3::new(scale, scale, scale)),
    true,
  )
  assert_eq(soldier.material_name(0), "chitin")
  near(soldier.material_roughness(0), 1.0)
  let soldier_mesh = soldier.merged_mesh()
  assert_eq(soldier_mesh.vertex_count(), soldier.vertex_count())
  assert_eq(soldier_mesh.index_count(), soldier.index_count())
}
