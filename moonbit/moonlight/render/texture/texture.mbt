///|
pub suberror TextureError {
  TextureError(String)
}

///|
pub fn TextureError::message(self : TextureError) -> String {
  let TextureError(text) = self
  text
}

///|
fn explain(text : String) -> TextureError {
  TextureError(text)
}

///|
pub enum Filter {
  Nearest
  Linear
}

///|
pub fn Filter::nearest() -> Filter {
  Nearest
}

///|
pub fn Filter::linear() -> Filter {
  Linear
}

///|
pub enum Address {
  Clamp
  Repeat
}

///|
pub fn Address::clamp() -> Address {
  Clamp
}

///|
pub fn Address::repeat() -> Address {
  Repeat
}

///|
// corresponds to kool 0.19.0 pipeline.SamplerSettings
pub(all) struct Sampler {
  min_filter : Filter
  mag_filter : Filter
  address : Address
}

///|
pub fn Sampler::clamp_nearest() -> Sampler {
  { min_filter: Nearest, mag_filter: Nearest, address: Clamp, }
}

///|
pub fn Sampler::repeat_linear() -> Sampler {
  { min_filter: Linear, mag_filter: Linear, address: Repeat, }
}

///|
pub enum TexFormat {
  Rgba8
}

///|
fn format_name(format : TexFormat) -> String {
  match format {
    Rgba8 => "rgba8"
  }
}

///|
fn filter_name(filter : Filter) -> String {
  match filter {
    Nearest => "nearest"
    Linear => "linear"
  }
}

///|
fn address_name(address : Address) -> String {
  match address {
    Clamp => "clamp"
    Repeat => "repeat"
  }
}

///|
// corresponds to kool 0.19.0 pipeline.Texture2d built from BufferedImageData2d
pub struct Texture2d {
  name : String
  width : Int32
  height : Int32
  bytes : Array[Byte]
  sampler : Sampler
  format : TexFormat
}

///|
/// RGBA8, tightly packed. Length must be `width * height * 4`.
pub fn Texture2d::rgba8(
  name : String,
  width : Int32,
  height : Int32,
  bytes : Array[Byte],
  sampler : Sampler,
) -> Texture2d raise TextureError {
  if name == "" {
    raise explain("texture name is empty")
  }
  if width <= 0 || height <= 0 {
    raise explain("texture size must be positive")
  }
  let expected = width * height * 4
  if bytes.length() != expected {
    raise explain("rgba8 byte length must be width * height * 4")
  }
  { name, width, height, bytes, sampler, format: Rgba8, }
}

///|
pub fn Texture2d::width(self : Texture2d) -> Int32 {
  self.width
}

///|
pub fn Texture2d::height(self : Texture2d) -> Int32 {
  self.height
}

///|
pub fn Texture2d::byte_count(self : Texture2d) -> Int32 {
  self.bytes.length()
}

///|
pub fn Texture2d::command(self : Texture2d) -> @gpu.Command {
  @gpu.Command::create_texture({
    name: self.name,
    width: self.width,
    height: self.height,
    format: format_name(self.format),
    min_filter: filter_name(self.sampler.min_filter),
    mag_filter: filter_name(self.sampler.mag_filter),
    address: address_name(self.sampler.address),
  })
}
