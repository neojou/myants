///|
fn expect_face(
  mesh : @scene.Mesh,
  normal : @math.Vec3,
  color : @math.Vec4,
) -> Unit raise {
  let mut found = 0
  for i in 0..<mesh.vertex_count() {
    let vertex = mesh.vertex(i)
    if vertex.normal.approx_eq(normal) {
      found = found + 1
      assert_eq(vertex.color.approx_eq(color, eps=0.0001), true)
    }
  }
  assert_eq(found, 4)
}

///|
test "colored cube uses kool linear Material face colors" {
  let mesh = @hello.colored_cube_mesh()
  assert_eq(mesh.vertex_count(), 24)
  assert_eq(mesh.index_count(), 36)
  assert_eq(@hello.vertex_bytes(mesh).length(), 960)
  assert_eq(@hello.index_bytes(mesh).length(), 144)
  expect_face(
    mesh,
    @math.Vec3::new(0.0, 1.0, 0.0),
    @math.Vec4::new(0.90466117, 0.05612849, 0.03688945, 1.0),
  )
  expect_face(
    mesh,
    @math.Vec3::new(0.0, -1.0, 0.0),
    @math.Vec4::new(1.0, 0.53327640, 0.00212469, 1.0),
  )
  expect_face(
    mesh,
    @math.Vec3::new(-1.0, 0.0, 0.0),
    @math.Vec4::new(0.04970657, 0.08228271, 0.46207700, 1.0),
  )
  expect_face(
    mesh,
    @math.Vec3::new(1.0, 0.0, 0.0),
    @math.Vec4::new(0.0, 0.50288646, 0.65837482, 1.0),
  )
  expect_face(
    mesh,
    @math.Vec3::new(0.0, 0.0, 1.0),
    @math.Vec4::new(0.33245154, 0.02028856, 0.43415364, 1.0),
  )
  expect_face(
    mesh,
    @math.Vec3::new(0.0, 0.0, -1.0),
    @math.Vec4::new(0.07227185, 0.42869050, 0.08021982, 1.0),
  )
  match mesh.material() {
    Some(Lit(lit)) => {
      let roughness : Float = 0.25
      let metallic : Float = 0.0
      assert_eq(lit.roughness, roughness)
      assert_eq(lit.metallic, metallic)
    }
    _ => assert_eq(false, true)
  }
}

///|
test "hello eye matches the orbit default and one second is 45 degrees" {
  let eye = @hello.hello_eye()
  assert_eq(
    eye.approx_eq(@math.Vec3::new(1.18479253, 2.0, 3.25519073), eps=0.0001),
    true,
  )
  let distance : Float = 4.0
  assert_eq((eye.length() - distance).abs() <= 0.00001, true)
  let scene = @hello.hello_scene()
  let aspect : Float = 1.6
  assert_eq(
    scene
    .camera()
    .projection(aspect)
    .approx_eq(@hello.hello_camera(aspect).projection(aspect)),
    true,
  )
  let cube = scene.child(scene.root(), 0)
  assert_eq(scene.name(cube), "cube")
  scene.update(1.0)
  let spun = @math.Quat::from_axis_angle(
    @math.Vec3::new(1.0, 0.0, 0.0),
    @math.rad(45.0),
  ).to_mat4()
  assert_eq(scene.world(cube).approx_eq(spun), true)
  let clear = scene.clear_color()
  assert_eq(clear.approx_eq(@math.Vec4::new(0.15, 0.16, 0.18, 1.0)), true)
}

///|
test "collect records the lit cube and the hello directional light" {
  let scene = @hello.hello_scene()
  scene.update(0.0)
  let backend = @record.RecordBackend::new()
  let commands = @render.collect(scene)
  for i in 0..<commands.length() {
    backend.submit(commands[i])
  }
  assert_eq(backend.command_count(), 4)
  match backend.command(0) {
    Begin(name) => assert_eq(name, "color")
    _ => assert_eq(false, true)
  }
  match backend.command(1) {
    Directional(direction, color, intensity) => {
      assert_eq(direction.approx_eq(@math.Vec3::new(-1.0, -1.0, -1.0)), true)
      assert_eq(color.approx_eq(@math.Vec3::new(1.0, 1.0, 1.0)), true)
      let five : Float = 5.0
      assert_eq(intensity, five)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(2) {
    Draw(key, instances, transparent) => {
      assert_eq(key, "lit")
      assert_eq(instances, 1)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(3) {
    End => ()
    _ => assert_eq(false, true)
  }
}
