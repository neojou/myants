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
pub enum Command {
  Begin(String)
  Draw(String, Int32, Bool)
  End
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
// corresponds to kool 0.19.0 pipeline.backend.RenderBackend
pub(open) trait Backend {
  fn name(Self) -> String
  fn supports_compute(Self) -> Bool
  fn coordinates(Self) -> DeviceCoordinates
}
