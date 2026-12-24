///|
fn expect_vec3(actual : @math.Vec3, expected : @math.Vec3) -> Unit raise {
  assert_eq(actual.approx_eq(expected), true)
}

///|
fn expect_mat(actual : @math.Mat4, expected : @math.Mat4) -> Unit raise {
  assert_eq(actual.approx_eq(expected), true)
}

///|
test "degrees convert to radians" {
  assert_eq((@math.rad(180.0) - @math.pi).abs() <= 0.00001, true)
  assert_eq((@math.deg(@math.pi) - 180.0).abs() <= 0.001, true)
}

///|
test "vector cross and normalize" {
  let x = @math.Vec3::new(1.0, 0.0, 0.0)
  let y = @math.Vec3::new(0.0, 1.0, 0.0)
  expect_vec3(x.cross(y), @math.Vec3::new(0.0, 0.0, 1.0))
  expect_vec3(@math.Vec3::new(3.0, 0.0, 0.0).normalize(), x)
  expect_vec3(x + y, @math.Vec3::new(1.0, 1.0, 0.0))
}

///|
test "matrix multiply applies scale before translation" {
  let translated = @math.Mat4::translation(1.0, 0.0, 0.0).mul(
    @math.Mat4::scale(2.0, 2.0, 2.0),
  )
  expect_vec3(
    translated.transform_point(@math.Vec3::new(1.0, 0.0, 0.0)),
    @math.Vec3::new(3.0, 0.0, 0.0),
  )
  let scaled_after = @math.Mat4::scale(2.0, 2.0, 2.0).mul(
    @math.Mat4::translation(1.0, 0.0, 0.0),
  )
  expect_vec3(
    scaled_after.transform_point(@math.Vec3::new(1.0, 0.0, 0.0)),
    @math.Vec3::new(4.0, 0.0, 0.0),
  )
}

///|
test "trs composes translation rotation and scale" {
  // 90 degrees about Z: (1,0,0) -> (0,1,0)
  let rotation = @math.Mat4::new(
    0.0, -1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0,
  )
  let world = @math.Mat4::trs(
    @math.Vec3::new(10.0, 0.0, 0.0),
    rotation,
    @math.Vec3::new(2.0, 2.0, 2.0),
  )
  expect_vec3(
    world.transform_point(@math.Vec3::new(1.0, 0.0, 0.0)),
    @math.Vec3::new(10.0, 2.0, 0.0),
  )
}

///|
test "translation is stored column major" {
  let packed = @math.Mat4::translation(4.0, 5.0, 6.0).to_column_major()
  assert_eq(packed[12], 4.0)
  assert_eq(packed[13], 5.0)
  assert_eq(packed[14], 6.0)
  assert_eq(packed[15], 1.0)
  assert_eq(packed[0], 1.0)
}

///|
test "look at places the eye at the origin looking down -Z" {
  let view = @math.Mat4::look_at(
    @math.Vec3::new(0.0, 0.0, 5.0),
    @math.Vec3::new(0.0, 0.0, 0.0),
    @math.Vec3::new(0.0, 1.0, 0.0),
  )
  expect_vec3(
    view.transform_point(@math.Vec3::new(0.0, 0.0, 5.0)),
    @math.Vec3::new(0.0, 0.0, 0.0),
  )
  expect_vec3(
    view.transform_point(@math.Vec3::new(0.0, 0.0, 4.0)),
    @math.Vec3::new(0.0, 0.0, -1.0),
  )
  expect_vec3(
    view.transform_point(@math.Vec3::new(1.0, 0.0, 5.0)),
    @math.Vec3::new(1.0, 0.0, 0.0),
  )
}

///|
test "orthographic uses zero-to-one depth and top-to-bottom Y" {
  let proj = @math.Mat4::orthographic(-2.0, 2.0, -1.0, 1.0, 1.0, 3.0)
  expect_mat(
    proj,
    @math.Mat4::new(
      0.5, 0.0, 0.0, 0.0, 0.0, -1.0, 0.0, 0.0, 0.0, 0.0, -0.5, -0.5, 0.0, 0.0, 0.0,
      1.0,
    ),
  )
  let near_corner = proj.transform_vec4(@math.Vec4::new(2.0, 1.0, -1.0, 1.0))
  assert_eq(near_corner.approx_eq(@math.Vec4::new(1.0, -1.0, 0.0, 1.0)), true)
  let far_center = proj.transform_vec4(@math.Vec4::new(0.0, 0.0, -3.0, 1.0))
  assert_eq(far_center.approx_eq(@math.Vec4::new(0.0, 0.0, 1.0, 1.0)), true)
}

///|
test "perspective maps the frustum to clip space" {
  let proj = @math.Mat4::perspective(@math.rad(90.0), 1.0, 1.0, 3.0)
  assert_eq(proj.m11 < 0.0, true)
  assert_eq((proj.m22 - -1.5).abs() <= 0.00001, true)
  assert_eq((proj.m23 - -1.5).abs() <= 0.00001, true)
  assert_eq(proj.m32, -1.0)
  assert_eq(proj.m33, 0.0)
  let near_center = proj.transform_vec4(@math.Vec4::new(0.0, 0.0, -1.0, 1.0))
  assert_eq(near_center.approx_eq(@math.Vec4::new(0.0, 0.0, 0.0, 1.0)), true)
  let far_center = proj.transform_vec4(@math.Vec4::new(0.0, 0.0, -3.0, 1.0))
  assert_eq((far_center.z / far_center.w - 1.0).abs() <= 0.00001, true)
  let near_top = proj.transform_vec4(@math.Vec4::new(0.0, 1.0, -1.0, 1.0))
  assert_eq((near_top.y / near_top.w - -1.0).abs() <= 0.0001, true)
}

///|
test "inverse undoes translation rotation and rejects a flat scale" {
  let translation = @math.Mat4::translation(4.0, 5.0, 6.0)
  match translation.inverse() {
    Some(inv) => expect_mat(inv.mul(translation), @math.Mat4::identity())
    None => assert_eq(false, true)
  }
  let rotation = @math.Mat4::new(
    0.0, -1.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0,
  )
  match rotation.inverse() {
    Some(inv) => expect_mat(inv.mul(rotation), @math.Mat4::identity())
    None => assert_eq(false, true)
  }
  match @math.Mat4::scale(0.0, 1.0, 1.0).inverse() {
    None => assert_eq(true, true)
    Some(_) => assert_eq(false, true)
  }
}
