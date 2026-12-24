///|
/// Right-handed view matrix. The camera looks from `eye` toward `target`, with -Z forward.
// corresponds to kool 0.19.0 Mat4f.lookAt
pub fn Mat4::look_at(eye : Vec3, target : Vec3, up : Vec3) -> Mat4 {
  let mut forward = target - eye
  let forward_len = forward.length()
  forward = if forward_len <= 0.00000001 {
    Vec3::new(0.0, 0.0, 1.0)
  } else {
    forward.scale(1.0 / forward_len)
  }
  let mut side = forward.cross(up)
  let side_len = side.length()
  side = if side_len <= 0.00000001 {
    let helper = if forward.dot(Vec3::new(0.0, 1.0, 0.0)).abs() > 0.99 {
      Vec3::new(0.0, 0.0, -1.0)
    } else {
      Vec3::new(0.0, 1.0, 0.0)
    }
    forward.cross(helper).normalize()
  } else {
    side.scale(1.0 / side_len)
  }
  let cam_up = side.cross(forward)
  Mat4::new(
    side.x,
    side.y,
    side.z,
    -side.dot(eye),
    cam_up.x,
    cam_up.y,
    cam_up.z,
    -cam_up.dot(eye),
    -forward.x,
    -forward.y,
    -forward.z,
    forward.dot(eye),
    0.0,
    0.0,
    0.0,
    1.0,
  )
}

///|
/// Perspective, depth 0..1, NDC Y top-to-bottom. `fovy_rad` is the vertical field of view.
// corresponds to kool 0.19.0 Mat4f.perspective with DepthRange.ZERO_TO_ONE, then m11 negated
pub fn Mat4::perspective(
  fovy_rad : Float,
  aspect : Float,
  near : Float,
  far : Float,
) -> Mat4 {
  let one : Float = 1.0
  let f = one / @stdmath.tanf(fovy_rad / 2.0)
  let range_recip = one / (near - far)
  let z = far * range_recip
  let zt = far * near * range_recip
  Mat4::new(
    f / aspect,
    0.0,
    0.0,
    0.0,
    0.0,
    -f,
    0.0,
    0.0,
    0.0,
    0.0,
    z,
    zt,
    0.0,
    0.0,
    -1.0,
    0.0,
  )
}

///|
/// Orthographic, depth 0..1, NDC Y top-to-bottom.
/// Eye-space Z is negative in front: z = -near maps to 0, z = -far maps to 1.
// corresponds to kool 0.19.0 Mat4f.orthographic with DepthRange.ZERO_TO_ONE, then the Y row negated
pub fn Mat4::orthographic(
  left : Float,
  right : Float,
  bottom : Float,
  top : Float,
  near : Float,
  far : Float,
) -> Mat4 {
  let one : Float = 1.0
  let two : Float = 2.0
  let width = one / (right - left)
  let height = one / (top - bottom)
  let depth = one / (far - near)
  let x = (right + left) * width
  let y = (top + bottom) * height
  Mat4::new(
    two * width,
    0.0,
    0.0,
    -x,
    0.0,
    -(two * height),
    0.0,
    y,
    0.0,
    0.0,
    -depth,
    -(near * depth),
    0.0,
    0.0,
    0.0,
    1.0,
  )
}
