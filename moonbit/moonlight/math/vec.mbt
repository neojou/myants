///|
// corresponds to kool 0.19.0 math.Vec2f
pub(all) struct Vec2 {
  x : Float
  y : Float
}

///|
pub fn Vec2::new(x : Float, y : Float) -> Vec2 {
  { x, y, }
}

///|
pub impl Add for Vec2 with fn add(self, other) {
  { x: self.x + other.x, y: self.y + other.y, }
}

///|
pub impl Sub for Vec2 with fn sub(self, other) {
  { x: self.x - other.x, y: self.y - other.y, }
}

///|
pub impl Neg for Vec2 with fn neg(self) {
  { x: -self.x, y: -self.y, }
}

///|
pub fn Vec2::scale(self : Vec2, factor : Float) -> Vec2 {
  { x: self.x * factor, y: self.y * factor, }
}

///|
pub fn Vec2::dot(self : Vec2, other : Vec2) -> Float {
  self.x * other.x + self.y * other.y
}

///|
pub fn Vec2::length(self : Vec2) -> Float {
  self.dot(self).sqrt()
}

///|
pub fn Vec2::normalize(self : Vec2) -> Vec2 {
  let len = self.length()
  if len <= 0.00000001 {
    self
  } else {
    self.scale(1.0 / len)
  }
}

///|
pub fn Vec2::approx_eq(
  self : Vec2,
  other : Vec2,
  eps~ : Float = 0.00001,
) -> Bool {
  (self.x - other.x).abs() <= eps && (self.y - other.y).abs() <= eps
}

///|
// corresponds to kool 0.19.0 math.Vec3f
pub(all) struct Vec3 {
  x : Float
  y : Float
  z : Float
}

///|
pub fn Vec3::new(x : Float, y : Float, z : Float) -> Vec3 {
  { x, y, z, }
}

///|
pub impl Add for Vec3 with fn add(self, other) {
  { x: self.x + other.x, y: self.y + other.y, z: self.z + other.z, }
}

///|
pub impl Sub for Vec3 with fn sub(self, other) {
  { x: self.x - other.x, y: self.y - other.y, z: self.z - other.z, }
}

///|
pub impl Neg for Vec3 with fn neg(self) {
  { x: -self.x, y: -self.y, z: -self.z, }
}

///|
pub fn Vec3::scale(self : Vec3, factor : Float) -> Vec3 {
  { x: self.x * factor, y: self.y * factor, z: self.z * factor, }
}

///|
pub fn Vec3::dot(self : Vec3, other : Vec3) -> Float {
  self.x * other.x + self.y * other.y + self.z * other.z
}

///|
pub fn Vec3::cross(self : Vec3, other : Vec3) -> Vec3 {
  {
    x: self.y * other.z - self.z * other.y,
    y: self.z * other.x - self.x * other.z,
    z: self.x * other.y - self.y * other.x,
  }
}

///|
pub fn Vec3::length(self : Vec3) -> Float {
  self.dot(self).sqrt()
}

///|
pub fn Vec3::normalize(self : Vec3) -> Vec3 {
  let len = self.length()
  if len <= 0.00000001 {
    self
  } else {
    self.scale(1.0 / len)
  }
}

///|
pub fn Vec3::approx_eq(
  self : Vec3,
  other : Vec3,
  eps~ : Float = 0.00001,
) -> Bool {
  (self.x - other.x).abs() <= eps &&
  (self.y - other.y).abs() <= eps &&
  (self.z - other.z).abs() <= eps
}

///|
// corresponds to kool 0.19.0 math.Vec4f
pub(all) struct Vec4 {
  x : Float
  y : Float
  z : Float
  w : Float
}

///|
pub fn Vec4::new(x : Float, y : Float, z : Float, w : Float) -> Vec4 {
  { x, y, z, w, }
}

///|
pub impl Add for Vec4 with fn add(self, other) {
  {
    x: self.x + other.x,
    y: self.y + other.y,
    z: self.z + other.z,
    w: self.w + other.w,
  }
}

///|
pub impl Sub for Vec4 with fn sub(self, other) {
  {
    x: self.x - other.x,
    y: self.y - other.y,
    z: self.z - other.z,
    w: self.w - other.w,
  }
}

///|
pub impl Neg for Vec4 with fn neg(self) {
  { x: -self.x, y: -self.y, z: -self.z, w: -self.w, }
}

///|
pub fn Vec4::scale(self : Vec4, factor : Float) -> Vec4 {
  {
    x: self.x * factor,
    y: self.y * factor,
    z: self.z * factor,
    w: self.w * factor,
  }
}

///|
pub fn Vec4::dot(self : Vec4, other : Vec4) -> Float {
  self.x * other.x + self.y * other.y + self.z * other.z + self.w * other.w
}

///|
pub fn Vec4::length(self : Vec4) -> Float {
  self.dot(self).sqrt()
}

///|
pub fn Vec4::approx_eq(
  self : Vec4,
  other : Vec4,
  eps~ : Float = 0.00001,
) -> Bool {
  (self.x - other.x).abs() <= eps &&
  (self.y - other.y).abs() <= eps &&
  (self.z - other.z).abs() <= eps &&
  (self.w - other.w).abs() <= eps
}
