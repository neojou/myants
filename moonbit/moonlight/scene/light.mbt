///|
// corresponds to kool 0.19.0 scene.Light.Directional
pub(all) struct DirectionalLight {
  direction : @math.Vec3
  color : @math.Vec3
  intensity : Float
}

///|
// corresponds to kool 0.19.0 scene.Light.Point
pub(all) struct PointLight {
  position : @math.Vec3
  color : @math.Vec3
  intensity : Float
}

///|
pub(all) struct AmbientLight {
  color : @math.Vec3
  intensity : Float
}

///|
pub enum Light {
  Directional(DirectionalLight)
  Point(PointLight)
  Ambient(AmbientLight)
}

///|
pub fn Light::directional(light : DirectionalLight) -> Light {
  Directional(light)
}

///|
pub fn Light::point(light : PointLight) -> Light {
  Point(light)
}

///|
pub fn Light::ambient(light : AmbientLight) -> Light {
  Ambient(light)
}
