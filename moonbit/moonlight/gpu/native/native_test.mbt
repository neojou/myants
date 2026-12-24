///|
test "native backend reports webgpu coordinates without a device" {
  let backend = @native.NativeBackend::new()
  assert_eq(@gpu.Backend::name(backend), "native")
  assert_eq(@gpu.Backend::supports_compute(backend), true)
  let coords = @gpu.Backend::coordinates(backend)
  match coords.y {
    TopToBottom => assert_eq(true, true)
    BottomToTop => assert_eq(false, true)
  }
  match coords.depth {
    ZeroToOne => assert_eq(true, true)
    NegativeOneToOne => assert_eq(false, true)
  }
  let color = @native.ClearColor::sea_green()
  let red : Float = 0.18
  let green : Float = 0.62
  let blue : Float = 0.45
  let alpha : Float = 1.0
  assert_eq(color.r, red)
  assert_eq(color.g, green)
  assert_eq(color.b, blue)
  assert_eq(color.a, alpha)
  let shader = @native.triangle_shader()
  assert_eq(shader.contains("fn vs_main"), true)
  assert_eq(shader.contains("0.0, 0.55"), true)
  assert_eq(shader.contains("-0.45"), true)
  assert_eq(shader.contains("1.0, 0.55, 0.15"), true)
}
