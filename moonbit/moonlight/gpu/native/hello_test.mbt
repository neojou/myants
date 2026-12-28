///|
test "hello frame uniform is 160 bytes and keeps the Y flip" {
  let model = @math.Mat4::identity()
  let mvp = @native.flip_clip_y(@math.Mat4::identity())
  let bytes = @native.hello_frame_bytes(
    mvp,
    model,
    @math.Vec3::new(-1.0, -1.0, -1.0),
    @math.Vec3::new(1.0, 1.0, 1.0),
    5.0,
  )
  assert_eq(bytes.length(), 160)
  assert_eq(@native.hello_shader().contains("fn vs_main"), true)
  // Column-major m11 of a Y-flipped identity is -1, at byte 20.
  assert_eq(bytes[20].to_int(), 0)
  assert_eq(bytes[21].to_int(), 0)
  assert_eq(bytes[22].to_int(), 0x80)
  assert_eq(bytes[23].to_int(), 0xBF)
}
