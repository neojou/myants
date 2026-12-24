///|
/// Float32 pi. MoonBit `Float` is 32-bit, matching kool's `*f` types.
pub let pi : Float = 3.14159274

///|
pub fn rad(degrees : Float) -> Float {
  degrees * pi / 180.0
}

///|
pub fn deg(radians : Float) -> Float {
  radians * 180.0 / pi
}
