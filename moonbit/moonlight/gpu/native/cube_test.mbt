///|
test "flip_clip_y negates the Y row and puts world up at the top" {
  let source = @math.Mat4::new(
    1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0,
    16.0,
  )
  let flipped = @native.flip_clip_y(source)
  let expect = @math.Mat4::new(
    1.0, 2.0, 3.0, 4.0, -5.0, -6.0, -7.0, -8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0,
    15.0, 16.0,
  )
  assert_eq(flipped.approx_eq(expect), true)
  let aspect : Float = 1.0
  let raw = @native.cube_mvp(aspect)
  let uploaded = @native.flip_clip_y(raw)
  let up = @math.Vec4::new(0.0, 0.5, 0.0, 1.0)
  let origin = @math.Vec4::new(0.0, 0.0, 0.0, 1.0)
  let raw_up = raw.transform_vec4(up)
  let raw_origin = raw.transform_vec4(origin)
  let up_ndc = uploaded.transform_vec4(up)
  let origin_ndc = uploaded.transform_vec4(origin)
  assert_eq(raw_up.y / raw_up.w < raw_origin.y / raw_origin.w, true)
  assert_eq(up_ndc.y / up_ndc.w > origin_ndc.y / origin_ndc.w, true)
}

///|
test "cube uniform bytes are 64 little-endian column-major floats" {
  let bytes = @native.mat4_column_major_bytes(@math.Mat4::identity())
  assert_eq(bytes.length(), 64)
  assert_eq(bytes[0].to_int(), 0)
  assert_eq(bytes[1].to_int(), 0)
  assert_eq(bytes[2].to_int(), 0x80)
  assert_eq(bytes[3].to_int(), 0x3F)
  assert_eq(bytes[4].to_int(), 0)
}

///|
test "cube shader names the six face colors and the clear is dark gray" {
  let shader = @native.cube_shader()
  assert_eq(shader.contains("fn vs_main"), true)
  assert_eq(shader.contains("mat4x4<f32>"), true)
  assert_eq(shader.contains("1.0, 0.0, 0.0"), true)
  assert_eq(shader.contains("0.0, 1.0, 0.0"), true)
  assert_eq(shader.contains("1.0, 1.0, 0.0"), true)
  assert_eq(shader.contains("0.55, 0.55, 0.55"), true)
  assert_eq(shader.contains("0.0, 0.0, 1.0"), true)
  assert_eq(shader.contains("1.0, 0.55, 0.15"), true)
  let color = @native.ClearColor::cube_background()
  let red : Float = 0.15
  let green : Float = 0.16
  let blue : Float = 0.18
  let alpha : Float = 1.0
  assert_eq(color.r, red)
  assert_eq(color.g, green)
  assert_eq(color.b, blue)
  assert_eq(color.a, alpha)
}
