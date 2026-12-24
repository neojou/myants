///|
test "record backend reports webgpu coordinates and stores draws" {
  let backend = @record.RecordBackend::new()
  assert_eq(@gpu.Backend::name(backend), "record")
  assert_eq(@gpu.Backend::supports_compute(backend), false)
  let coords = @gpu.Backend::coordinates(backend)
  match coords.y {
    TopToBottom => assert_eq(true, true)
    BottomToTop => assert_eq(false, true)
  }
  match coords.depth {
    ZeroToOne => assert_eq(true, true)
    NegativeOneToOne => assert_eq(false, true)
  }
  backend.submit(@gpu.Command::begin("color"))
  backend.submit(@gpu.Command::draw("opaque", 3, false))
  backend.submit(@gpu.Command::end())
  assert_eq(backend.command_count(), 3)
  match backend.command(1) {
    Draw(key, instances, transparent) => {
      assert_eq(key, "opaque")
      assert_eq(instances, 3)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
}
