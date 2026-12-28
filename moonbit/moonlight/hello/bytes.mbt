///|
fn push_f32(out : Array[Byte], value : Float) -> Unit {
  let bits : UInt32 = value.reinterpret_as_int().reinterpret_as_uint()
  out.push((bits & 0xFF).to_byte())
  out.push(((bits >> 8) & 0xFF).to_byte())
  out.push(((bits >> 16) & 0xFF).to_byte())
  out.push(((bits >> 24) & 0xFF).to_byte())
}

///|
fn push_vec3(out : Array[Byte], value : @math.Vec3) -> Unit {
  push_f32(out, value.x)
  push_f32(out, value.y)
  push_f32(out, value.z)
}

///|
fn push_vec4(out : Array[Byte], value : @math.Vec4) -> Unit {
  push_f32(out, value.x)
  push_f32(out, value.y)
  push_f32(out, value.z)
  push_f32(out, value.w)
}

///|
// Tight position, normal, color. 40 bytes per vertex, little-endian.
pub fn vertex_bytes(mesh : @scene.Mesh) -> Bytes {
  let out : Array[Byte] = []
  for i in 0..<mesh.vertex_count() {
    let vertex = mesh.vertex(i)
    push_vec3(out, vertex.position)
    push_vec3(out, vertex.normal)
    push_vec4(out, vertex.color)
  }
  Bytes::from_array(out)
}

///|
fn push_i32(out : Array[Byte], value : Int32) -> Unit {
  let bits = value.reinterpret_as_uint()
  out.push((bits & 0xFF).to_byte())
  out.push(((bits >> 8) & 0xFF).to_byte())
  out.push(((bits >> 16) & 0xFF).to_byte())
  out.push(((bits >> 24) & 0xFF).to_byte())
}

///|
pub fn index_bytes(mesh : @scene.Mesh) -> Bytes {
  let out : Array[Byte] = []
  for i in 0..<mesh.index_count() {
    push_i32(out, mesh.index(i))
  }
  Bytes::from_array(out)
}
