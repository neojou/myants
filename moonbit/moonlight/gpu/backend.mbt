///|
pub enum NdcY {
  TopToBottom
  BottomToTop
}

///|
pub enum DepthSpan {
  ZeroToOne
  NegativeOneToOne
}

///|
// corresponds to kool 0.19.0 pipeline.backend.DeviceCoordinates
pub(all) struct DeviceCoordinates {
  y : NdcY
  depth : DepthSpan
}

///|
pub fn DeviceCoordinates::webgpu() -> DeviceCoordinates {
  { y: TopToBottom, depth: ZeroToOne, }
}

///|
// Recorded description of a 2D texture. Pixels stay with the caller.
pub(all) struct TextureDesc {
  name : String
  width : Int32
  height : Int32
  format : String
  min_filter : String
  mag_filter : String
  address : String
}

///|
pub enum Command {
  Begin(String)
  Draw(String, Int32, Bool)
  End
  Directional(@math.Vec3, @math.Vec3, Float)
  Ambient(@math.Vec3, Float)
  CreateTexture(TextureDesc)
}

///|
pub fn Command::begin(name : String) -> Command {
  Begin(name)
}

///|
pub fn Command::draw(
  key : String,
  instances : Int32,
  transparent : Bool,
) -> Command {
  Draw(key, instances, transparent)
}

///|
pub fn Command::end() -> Command {
  End
}

///|
pub fn Command::directional(
  direction : @math.Vec3,
  color : @math.Vec3,
  intensity : Float,
) -> Command {
  Directional(direction, color, intensity)
}

///|
pub fn Command::ambient(color : @math.Vec3, intensity : Float) -> Command {
  Ambient(color, intensity)
}

///|
pub fn Command::create_texture(desc : TextureDesc) -> Command {
  CreateTexture(desc)
}

///|
// corresponds to kool 0.19.0 pipeline.backend.RenderBackend
pub(open) trait Backend {
  fn name(Self) -> String
  fn supports_compute(Self) -> Bool
  fn coordinates(Self) -> DeviceCoordinates
}
