///|
// corresponds to kool 0.19.0 pipeline.backend.RenderBackend on a native device
pub struct NativeBackend {
  name_tag : String
}

///|
pub fn NativeBackend::new() -> NativeBackend {
  { name_tag: "native", }
}

///|
pub impl @gpu.Backend for NativeBackend with fn name(self) {
  self.name_tag
}

///|
// wgpu-native can run compute shaders. moonlight does not expose that API yet.
pub impl @gpu.Backend for NativeBackend with fn supports_compute(_self) {
  true
}

///|
pub impl @gpu.Backend for NativeBackend with fn coordinates(_self) {
  @gpu.DeviceCoordinates::webgpu()
}

///|
pub impl @gpu.Backend for NativeBackend

///|
// First native window clear. Neo confirms the pixels on macOS.
pub(all) struct ClearColor {
  r : Float
  g : Float
  b : Float
  a : Float
}

///|
pub fn ClearColor::sea_green() -> ClearColor {
  { r: 0.18, g: 0.62, b: 0.45, a: 1.0, }
}

///|
pub fn ClearColor::cube_background() -> ClearColor {
  { r: 0.15, g: 0.16, b: 0.18, a: 1.0, }
}
