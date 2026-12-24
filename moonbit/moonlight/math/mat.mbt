///|
// corresponds to kool 0.19.0 math.Mat4f
// Names are m<row><col>. GPU upload is column-major via `to_column_major`.
// Projection uses depth 0..1 and NDC Y top-to-bottom (kool DeviceCoordinates.WEB_GPU).
pub(all) struct Mat4 {
  m00 : Float
  m01 : Float
  m02 : Float
  m03 : Float
  m10 : Float
  m11 : Float
  m12 : Float
  m13 : Float
  m20 : Float
  m21 : Float
  m22 : Float
  m23 : Float
  m30 : Float
  m31 : Float
  m32 : Float
  m33 : Float
}

///|
pub fn Mat4::new(
  m00 : Float,
  m01 : Float,
  m02 : Float,
  m03 : Float,
  m10 : Float,
  m11 : Float,
  m12 : Float,
  m13 : Float,
  m20 : Float,
  m21 : Float,
  m22 : Float,
  m23 : Float,
  m30 : Float,
  m31 : Float,
  m32 : Float,
  m33 : Float,
) -> Mat4 {
  {
    m00,
    m01,
    m02,
    m03,
    m10,
    m11,
    m12,
    m13,
    m20,
    m21,
    m22,
    m23,
    m30,
    m31,
    m32,
    m33,
  }
}

///|
pub fn Mat4::identity() -> Mat4 {
  Mat4::new(
    1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0,
  )
}

///|
pub fn Mat4::mul(self : Mat4, that : Mat4) -> Mat4 {
  Mat4::new(
    self.m00 * that.m00 +
    self.m01 * that.m10 +
    self.m02 * that.m20 +
    self.m03 * that.m30,
    self.m00 * that.m01 +
    self.m01 * that.m11 +
    self.m02 * that.m21 +
    self.m03 * that.m31,
    self.m00 * that.m02 +
    self.m01 * that.m12 +
    self.m02 * that.m22 +
    self.m03 * that.m32,
    self.m00 * that.m03 +
    self.m01 * that.m13 +
    self.m02 * that.m23 +
    self.m03 * that.m33,
    self.m10 * that.m00 +
    self.m11 * that.m10 +
    self.m12 * that.m20 +
    self.m13 * that.m30,
    self.m10 * that.m01 +
    self.m11 * that.m11 +
    self.m12 * that.m21 +
    self.m13 * that.m31,
    self.m10 * that.m02 +
    self.m11 * that.m12 +
    self.m12 * that.m22 +
    self.m13 * that.m32,
    self.m10 * that.m03 +
    self.m11 * that.m13 +
    self.m12 * that.m23 +
    self.m13 * that.m33,
    self.m20 * that.m00 +
    self.m21 * that.m10 +
    self.m22 * that.m20 +
    self.m23 * that.m30,
    self.m20 * that.m01 +
    self.m21 * that.m11 +
    self.m22 * that.m21 +
    self.m23 * that.m31,
    self.m20 * that.m02 +
    self.m21 * that.m12 +
    self.m22 * that.m22 +
    self.m23 * that.m32,
    self.m20 * that.m03 +
    self.m21 * that.m13 +
    self.m22 * that.m23 +
    self.m23 * that.m33,
    self.m30 * that.m00 +
    self.m31 * that.m10 +
    self.m32 * that.m20 +
    self.m33 * that.m30,
    self.m30 * that.m01 +
    self.m31 * that.m11 +
    self.m32 * that.m21 +
    self.m33 * that.m31,
    self.m30 * that.m02 +
    self.m31 * that.m12 +
    self.m32 * that.m22 +
    self.m33 * that.m32,
    self.m30 * that.m03 +
    self.m31 * that.m13 +
    self.m32 * that.m23 +
    self.m33 * that.m33,
  )
}

///|
pub impl Mul for Mat4 with fn mul(self, that) {
  Mat4::mul(self, that)
}

///|
pub fn Mat4::transform_vec4(self : Mat4, v : Vec4) -> Vec4 {
  Vec4::new(
    v.x * self.m00 + v.y * self.m01 + v.z * self.m02 + v.w * self.m03,
    v.x * self.m10 + v.y * self.m11 + v.z * self.m12 + v.w * self.m13,
    v.x * self.m20 + v.y * self.m21 + v.z * self.m22 + v.w * self.m23,
    v.x * self.m30 + v.y * self.m31 + v.z * self.m32 + v.w * self.m33,
  )
}

///|
pub fn Mat4::transform_point(self : Mat4, v : Vec3) -> Vec3 {
  let p = self.transform_vec4(Vec4::new(v.x, v.y, v.z, 1.0))
  Vec3::new(p.x, p.y, p.z)
}

///|
pub fn Mat4::translation(x : Float, y : Float, z : Float) -> Mat4 {
  Mat4::new(
    1.0, 0.0, 0.0, x, 0.0, 1.0, 0.0, y, 0.0, 0.0, 1.0, z, 0.0, 0.0, 0.0, 1.0,
  )
}

///|
pub fn Mat4::scale(x : Float, y : Float, z : Float) -> Mat4 {
  Mat4::new(
    x, 0.0, 0.0, 0.0, 0.0, y, 0.0, 0.0, 0.0, 0.0, z, 0.0, 0.0, 0.0, 0.0, 1.0,
  )
}

///|
/// `translation * rotation * scale`. Scale is applied first.
pub fn Mat4::trs(translation : Vec3, rotation : Mat4, scale : Vec3) -> Mat4 {
  Mat4::translation(translation.x, translation.y, translation.z)
  .mul(rotation)
  .mul(Mat4::scale(scale.x, scale.y, scale.z))
}

///|
/// Column-major 16 floats: column 0, then column 1, and so on.
pub fn Mat4::to_column_major(self : Mat4) -> Array[Float] {
  [
    self.m00,
    self.m10,
    self.m20,
    self.m30,
    self.m01,
    self.m11,
    self.m21,
    self.m31,
    self.m02,
    self.m12,
    self.m22,
    self.m32,
    self.m03,
    self.m13,
    self.m23,
    self.m33,
  ]
}

///|
pub fn Mat4::approx_eq(
  self : Mat4,
  other : Mat4,
  eps~ : Float = 0.00001,
) -> Bool {
  (self.m00 - other.m00).abs() <= eps &&
  (self.m01 - other.m01).abs() <= eps &&
  (self.m02 - other.m02).abs() <= eps &&
  (self.m03 - other.m03).abs() <= eps &&
  (self.m10 - other.m10).abs() <= eps &&
  (self.m11 - other.m11).abs() <= eps &&
  (self.m12 - other.m12).abs() <= eps &&
  (self.m13 - other.m13).abs() <= eps &&
  (self.m20 - other.m20).abs() <= eps &&
  (self.m21 - other.m21).abs() <= eps &&
  (self.m22 - other.m22).abs() <= eps &&
  (self.m23 - other.m23).abs() <= eps &&
  (self.m30 - other.m30).abs() <= eps &&
  (self.m31 - other.m31).abs() <= eps &&
  (self.m32 - other.m32).abs() <= eps &&
  (self.m33 - other.m33).abs() <= eps
}

///|
fn aug_swap(m : Array[Float], r0 : Int32, r1 : Int32) -> Unit {
  if r0 == r1 {
    return
  }
  for j in 0..<8 {
    let i0 = r0 * 8 + j
    let i1 = r1 * 8 + j
    let tmp = m[i0]
    m[i0] = m[i1]
    m[i1] = tmp
  }
}

///|
/// Gauss-Jordan inverse. `None` when the matrix is singular at float32 scale.
pub fn Mat4::inverse(self : Mat4) -> Mat4? {
  let m = [
    self.m00,
    self.m01,
    self.m02,
    self.m03,
    1.0,
    0.0,
    0.0,
    0.0,
    self.m10,
    self.m11,
    self.m12,
    self.m13,
    0.0,
    1.0,
    0.0,
    0.0,
    self.m20,
    self.m21,
    self.m22,
    self.m23,
    0.0,
    0.0,
    1.0,
    0.0,
    self.m30,
    self.m31,
    self.m32,
    self.m33,
    0.0,
    0.0,
    0.0,
    1.0,
  ]
  for col in 0..<4 {
    let mut pivot = col
    let mut best = m[col * 8 + col].abs()
    for row in (col + 1)..<4 {
      let value = m[row * 8 + col].abs()
      if value > best {
        best = value
        pivot = row
      }
    }
    if best <= 0.0000001 {
      return None
    }
    aug_swap(m, col, pivot)
    let diag = m[col * 8 + col]
    for j in col..<8 {
      m[col * 8 + j] = m[col * 8 + j] / diag
    }
    for row in 0..<4 {
      if row != col {
        let factor = m[row * 8 + col]
        for j in col..<8 {
          m[row * 8 + j] = m[row * 8 + j] - factor * m[col * 8 + j]
        }
      }
    }
  }
  Some(
    Mat4::new(
      m[4],
      m[5],
      m[6],
      m[7],
      m[12],
      m[13],
      m[14],
      m[15],
      m[20],
      m[21],
      m[22],
      m[23],
      m[28],
      m[29],
      m[30],
      m[31],
    ),
  )
}
