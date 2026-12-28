///|
fn reject(bytes : Bytes, needle : String) -> Unit raise {
  let mut accepted = false
  try {
    let _ = @assets.parse_glb(bytes)
    accepted = true
  } catch {
    err => assert_eq(err.message().contains(needle), true)
  }
  assert_eq(accepted, false)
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
test "bad glb bytes return an error" {
  reject(Bytes::make(0, (0).to_byte()), "glb")
  reject(Bytes::make(8, (0).to_byte()), "glb")
  reject(Bytes::make(20, (0).to_byte()), "glb")
}

///|
test "memory loader returns stored bytes and rejects an unknown path" {
  let memory = @assets.Memory::new()
  let bytes = @moongltf.sample_triangle_glb()
  memory.insert("tri.glb", bytes)
  let loaded = @assets.Loader::read(memory, "tri.glb")
  let doc = @assets.parse_glb(loaded)
  assert_eq(doc.vertex_count(), 3)
  let mut accepted = false
  try {
    let _ = @assets.Loader::read(memory, "missing.glb")
    accepted = true
  } catch {
    err => assert_eq(err.message(), "glb: no bytes at missing.glb")
  }
  assert_eq(accepted, false)
}

///|
test "a parsed primitive draws as lit instances" {
  let doc = @assets.parse_glb(@moongltf.sample_triangle_glb())
  assert_eq(doc.node_count(), 1)
  assert_eq(doc.mesh_count(), 1)
  assert_eq(doc.material_count(), 1)
  assert_eq(doc.vertex_count(), 3)
  assert_eq(doc.index_count(), 3)
  assert_eq(doc.node_name(0), "Triangle")
  assert_eq(doc.node_mesh(0), Some(0))
  assert_eq(
    doc.node_translation(0).approx_eq(@math.Vec3::new(0.0, 0.0, 0.0)),
    true,
  )
  assert_eq(doc.node_rotation(0).approx_eq(@math.Quat::identity()), true)
  assert_eq(doc.node_scale(0).approx_eq(@math.Vec3::new(1.0, 1.0, 1.0)), true)
  assert_eq(doc.material_name(0), "Mat0")
  assert_eq(doc.material_double_sided(0), true)
  near(doc.material_metallic(0), 0.25)
  near(doc.material_roughness(0), 0.75)
  assert_eq(
    doc.material_color(0).approx_eq(@math.Vec4::new(1.0, 0.5, 0.25, 1.0)),
    true,
  )
  let origin = doc.primitive_vertex(0, 0, 0)
  let right = doc.primitive_vertex(0, 0, 1)
  let up = doc.primitive_vertex(0, 0, 2)
  assert_eq(origin.position.approx_eq(@math.Vec3::new(0.0, 0.0, 0.0)), true)
  assert_eq(right.position.approx_eq(@math.Vec3::new(1.0, 0.0, 0.0)), true)
  assert_eq(up.position.approx_eq(@math.Vec3::new(0.0, 1.0, 0.0)), true)
  assert_eq(origin.normal.approx_eq(@math.Vec3::new(0.0, 0.0, 1.0)), true)
  assert_eq(origin.color.approx_eq(@math.Vec4::new(1.0, 1.0, 1.0, 1.0)), true)
  assert_eq(doc.primitive_index(0, 0, 0), 0)
  assert_eq(doc.primitive_index(0, 0, 1), 1)
  assert_eq(doc.primitive_index(0, 0, 2), 2)
  let baked = doc.merged_mesh()
  assert_eq(baked.vertex_count(), 3)
  assert_eq(baked.index_count(), 3)
  let baked_origin = baked.vertex(0)
  assert_eq(
    baked_origin.position.approx_eq(@math.Vec3::new(0.0, 0.0, 0.0)),
    true,
  )
  assert_eq(
    baked.vertex(1).position.approx_eq(@math.Vec3::new(1.0, 0.0, 0.0)),
    true,
  )
  assert_eq(
    baked.vertex(2).position.approx_eq(@math.Vec3::new(0.0, 1.0, 0.0)),
    true,
  )
  assert_eq(baked_origin.normal.approx_eq(@math.Vec3::new(0.0, 0.0, 1.0)), true)
  assert_eq(
    baked_origin.color.approx_eq(@math.Vec4::new(1.0, 0.5, 0.25, 1.0)),
    true,
  )
  assert_eq(baked.index(0), 0)
  assert_eq(baked.index(1), 1)
  assert_eq(baked.index(2), 2)
  let mesh = doc.instanced_mesh(0, 0, 4)
  assert_eq(mesh.vertex_count(), 3)
  assert_eq(mesh.index_count(), 3)
  assert_eq(mesh.instance_count(), 4)
  assert_eq(mesh.casts_shadow(), true)
  assert_eq(mesh.is_transparent(), false)
  match mesh.material() {
    Some(Lit(lit)) => {
      near(lit.metallic, 0.25)
      near(lit.roughness, 0.75)
      assert_eq(
        lit.base_color.approx_eq(@math.Vec4::new(1.0, 0.5, 0.25, 1.0)),
        true,
      )
    }
    _ => assert_eq(false, true)
  }
  let scene = @scene.Scene::new("world")
  let id = scene.add(scene.root(), "tri")
  scene.set_mesh(id, mesh)
  scene.update(0.0)
  let commands = @render.collect(scene)
  assert_eq(commands.length(), 3)
  match commands[0] {
    Begin(name) => assert_eq(name, "color")
    _ => assert_eq(false, true)
  }
  match commands[1] {
    Draw(key, instances, transparent) => {
      assert_eq(key, "lit")
      assert_eq(instances, 4)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
  match commands[2] {
    End => assert_eq(true, true)
    _ => assert_eq(false, true)
  }
  let mut accepted = false
  try {
    let _ = doc.instanced_mesh(3, 0, 1)
    accepted = true
  } catch {
    err => assert_eq(err.message(), "glb: mesh index out of range")
  }
  assert_eq(accepted, false)
}
