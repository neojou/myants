///|
test "quaternion rotates a vector ninety degrees about Z" {
  let turn = @math.Quat::from_axis_angle(
    @math.Vec3::new(0.0, 0.0, 1.0),
    @math.rad(90.0),
  )
  let rotated = turn.rotate(@math.Vec3::new(1.0, 0.0, 0.0))
  assert_eq(rotated.approx_eq(@math.Vec3::new(0.0, 1.0, 0.0), eps=0.0001), true)
  let half_turn = turn.mul(turn)
  let flipped = half_turn.rotate(@math.Vec3::new(1.0, 0.0, 0.0))
  assert_eq(
    flipped.approx_eq(@math.Vec3::new(-1.0, 0.0, 0.0), eps=0.0001),
    true,
  )
}

///|
test "ray hits, misses, and starts inside an aabb" {
  let box = @math.Aabb::new(
    @math.Vec3::new(-1.0, -1.0, -1.0),
    @math.Vec3::new(1.0, 1.0, 1.0),
  )
  let toward = @math.Ray::new(
    @math.Vec3::new(-2.0, 0.0, 0.0),
    @math.Vec3::new(1.0, 0.0, 0.0),
  )
  match toward.intersect_aabb(box) {
    Some(t) => assert_eq((t - 1.0).abs() <= 0.00001, true)
    None => assert_eq(false, true)
  }
  assert_eq(toward.at(1.0).approx_eq(@math.Vec3::new(-1.0, 0.0, 0.0)), true)
  let away = @math.Ray::new(
    @math.Vec3::new(0.0, 2.0, 0.0),
    @math.Vec3::new(0.0, 1.0, 0.0),
  )
  match away.intersect_aabb(box) {
    None => assert_eq(true, true)
    Some(_) => assert_eq(false, true)
  }
  let inside = @math.Ray::new(
    @math.Vec3::new(0.0, 0.0, 0.0),
    @math.Vec3::new(0.0, 1.0, 0.0),
  )
  match inside.intersect_aabb(box) {
    Some(t) => assert_eq(t, 0.0)
    None => assert_eq(false, true)
  }
  assert_eq(box.contains_point(@math.Vec3::new(0.0, 0.0, 0.0)), true)
  assert_eq(box.contains_point(@math.Vec3::new(2.0, 0.0, 0.0)), false)
  let grown = box.union(
    @math.Aabb::new(
      @math.Vec3::new(2.0, 2.0, 2.0),
      @math.Vec3::new(3.0, 3.0, 3.0),
    ),
  )
  assert_eq(grown.contains_point(@math.Vec3::new(3.0, 3.0, 3.0)), true)
  assert_eq(grown.min.approx_eq(@math.Vec3::new(-1.0, -1.0, -1.0)), true)
}
