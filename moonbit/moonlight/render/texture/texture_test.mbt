///|
fn fill(n : Int32) -> Array[Byte] {
  let bytes = []
  for _ in 0..<n {
    bytes.push((0).to_byte())
  }
  bytes
}

///|
test "rgba8 texture records size format and sampler" {
  let tex = @texture.Texture2d::rgba8(
    "marker",
    2,
    2,
    fill(16),
    @texture.Sampler::repeat_linear(),
  )
  assert_eq(tex.width(), 2)
  assert_eq(tex.height(), 2)
  assert_eq(tex.byte_count(), 16)
  match tex.command() {
    CreateTexture(desc) => {
      assert_eq(desc.name, "marker")
      assert_eq(desc.width, 2)
      assert_eq(desc.height, 2)
      assert_eq(desc.format, "rgba8")
      assert_eq(desc.min_filter, "linear")
      assert_eq(desc.mag_filter, "linear")
      assert_eq(desc.address, "repeat")
    }
    _ => assert_eq(false, true)
  }
  let nearest = @texture.Texture2d::rgba8(
    "icon",
    1,
    1,
    fill(4),
    @texture.Sampler::clamp_nearest(),
  )
  match nearest.command() {
    CreateTexture(desc) => {
      assert_eq(desc.min_filter, "nearest")
      assert_eq(desc.mag_filter, "nearest")
      assert_eq(desc.address, "clamp")
    }
    _ => assert_eq(false, true)
  }
}

///|
fn reject_rgba8(
  name : String,
  width : Int32,
  height : Int32,
  bytes : Array[Byte],
  expected : String,
) -> Unit raise {
  let mut accepted = false
  try {
    let _ = @texture.Texture2d::rgba8(
      name,
      width,
      height,
      bytes,
      @texture.Sampler::clamp_nearest(),
    )
    accepted = true
  } catch {
    err => assert_eq(err.message(), expected)
  }
  assert_eq(accepted, false)
}

///|
test "rgba8 texture rejects an empty name a bad size or a short buffer" {
  reject_rgba8("", 1, 1, fill(4), "texture name is empty")
  reject_rgba8("bad", 0, 1, fill(0), "texture size must be positive")
  reject_rgba8(
    "bad",
    1,
    1,
    fill(3),
    "rgba8 byte length must be width * height * 4",
  )
}
