///|
// corresponds to kool 0.19.0 scene.TrsTransformF
pub(all) struct Transform {
  translation : @math.Vec3
  rotation : @math.Quat
  scale : @math.Vec3
}

///|
pub fn Transform::identity() -> Transform {
  {
    translation: @math.Vec3::new(0.0, 0.0, 0.0),
    rotation: @math.Quat::identity(),
    scale: @math.Vec3::new(1.0, 1.0, 1.0),
  }
}

///|
pub fn Transform::new(
  translation : @math.Vec3,
  rotation : @math.Quat,
  scale : @math.Vec3,
) -> Transform {
  { translation, rotation, scale, }
}

///|
pub fn Transform::to_mat4(self : Transform) -> @math.Mat4 {
  @math.Mat4::trs(self.translation, self.rotation.to_mat4(), self.scale)
}
