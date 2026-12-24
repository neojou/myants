///|
// corresponds to kool 0.19.0 math.QuatF
// `w` is the scalar part. Hamilton product. Right-handed rotation.
pub(all) struct Quat {
  x : Float
  y : Float
  z : Float
  w : Float
}

///|
pub fn Quat::new(x : Float, y : Float, z : Float, w : Float) -> Quat {
  { x, y, z, w, }
}

///|
pub fn Quat::identity() -> Quat {
  { x: 0.0, y: 0.0, z: 0.0, w: 1.0, }
}

///|
pub fn Quat::from_axis_angle(axis : Vec3, radians : Float) -> Quat {
  let two : Float = 2.0
  let half = radians / two
  let scale = @stdmath.sinf(half)
  let normal = axis.normalize()
  {
    x: normal.x * scale,
    y: normal.y * scale,
    z: normal.z * scale,
    w: @stdmath.cosf(half),
  }
}

///|
pub fn Quat::mul(self : Quat, other : Quat) -> Quat {
  {
    x: self.w * other.x + self.x * other.w + self.y * other.z - self.z * other.y,
    y: self.w * other.y - self.x * other.z + self.y * other.w + self.z * other.x,
    z: self.w * other.z + self.x * other.y - self.y * other.x + self.z * other.w,
    w: self.w * other.w - self.x * other.x - self.y * other.y - self.z * other.z,
  }
}

///|
pub impl Mul for Quat with fn mul(self, other) {
  Quat::mul(self, other)
}

///|
pub fn Quat::normalize(self : Quat) -> Quat {
  let len = (self.x * self.x +
  self.y * self.y +
  self.z * self.z +
  self.w * self.w).sqrt()
  if len <= 0.00000001 {
    Quat::identity()
  } else {
    { x: self.x / len, y: self.y / len, z: self.z / len, w: self.w / len, }
  }
}

///|
pub fn Quat::conjugate(self : Quat) -> Quat {
  { x: -self.x, y: -self.y, z: -self.z, w: self.w, }
}

///|
pub fn Quat::to_mat4(self : Quat) -> Mat4 {
  let q = self.normalize()
  let x = q.x
  let y = q.y
  let z = q.z
  let w = q.w
  let one : Float = 1.0
  let two : Float = 2.0
  let xx = x * x
  let yy = y * y
  let zz = z * z
  let xy = x * y
  let xz = x * z
  let yz = y * z
  let wx = w * x
  let wy = w * y
  let wz = w * z
  Mat4::new(
    one - two * (yy + zz),
    two * (xy - wz),
    two * (xz + wy),
    0.0,
    two * (xy + wz),
    one - two * (xx + zz),
    two * (yz - wx),
    0.0,
    two * (xz - wy),
    two * (yz + wx),
    one - two * (xx + yy),
    0.0,
    0.0,
    0.0,
    0.0,
    1.0,
  )
}

///|
pub fn Quat::rotate(self : Quat, v : Vec3) -> Vec3 {
  self.to_mat4().transform_point(v)
}

///|
pub fn Quat::approx_eq(
  self : Quat,
  other : Quat,
  eps~ : Float = 0.00001,
) -> Bool {
  (self.x - other.x).abs() <= eps &&
  (self.y - other.y).abs() <= eps &&
  (self.z - other.z).abs() <= eps &&
  (self.w - other.w).abs() <= eps
}
