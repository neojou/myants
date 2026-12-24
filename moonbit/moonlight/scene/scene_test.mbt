///|
test "parent transform moves the child in world space" {
  let scene = @scene.Scene::new("world")
  let child = scene.add(scene.root(), "child")
  let grand = scene.add(child, "grand")
  scene.set_transform(
    scene.root(),
    @scene.Transform::new(
      @math.Vec3::new(10.0, 0.0, 0.0),
      @math.Quat::identity(),
      @math.Vec3::new(1.0, 1.0, 1.0),
    ),
  )
  scene.set_transform(
    child,
    @scene.Transform::new(
      @math.Vec3::new(1.0, 0.0, 0.0),
      @math.Quat::identity(),
      @math.Vec3::new(1.0, 1.0, 1.0),
    ),
  )
  scene.set_transform(
    grand,
    @scene.Transform::new(
      @math.Vec3::new(0.0, 2.0, 0.0),
      @math.Quat::from_axis_angle(
        @math.Vec3::new(0.0, 0.0, 1.0),
        @math.rad(90.0),
      ),
      @math.Vec3::new(1.0, 1.0, 1.0),
    ),
  )
  scene.update(0.016)
  let origin = scene
    .world(grand)
    .transform_point(@math.Vec3::new(0.0, 0.0, 0.0))
  assert_eq(origin.approx_eq(@math.Vec3::new(11.0, 2.0, 0.0)), true)
  // 90 degrees about Z turns the child's local +X into +Y, then the parents translate.
  let axis = scene.world(grand).transform_point(@math.Vec3::new(1.0, 0.0, 0.0))
  assert_eq(axis.approx_eq(@math.Vec3::new(11.0, 3.0, 0.0), eps=0.0001), true)
  match scene.parent(grand) {
    Some(parent) => assert_eq(parent, child)
    None => assert_eq(false, true)
  }
}

///|
test "update callback runs once per frame" {
  let scene = @scene.Scene::new("world")
  let child = scene.add(scene.root(), "child")
  let calls = [0]
  scene.on_update(child, fn(_dt) { calls[0] = calls[0] + 1 })
  scene.update(0.016)
  scene.update(0.016)
  assert_eq(calls[0], 2)
  assert_eq(scene.clear_color().w, 1.0)
  assert_eq(scene.visible(child), true)
  scene.set_visible(child, false)
  assert_eq(scene.visible(child), false)
}
