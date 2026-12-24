///|
pub(all) struct Vertex {
  position : @math.Vec3
  normal : @math.Vec3
}

///|
// corresponds to kool 0.19.0 scene.InstanceLayouts.ModelMatColor
pub(all) struct Instance {
  model : @math.Mat4
  color : @math.Vec4
}

///|
// corresponds to kool 0.19.0 scene.Mesh and MeshInstanceList
pub struct Mesh {
  vertices : Array[Vertex]
  indices : Array[Int32]
  instances : Array[Instance]
  cast_shadow : Bool
  transparent : Bool
}

///|
pub fn Mesh::new(
  vertices : Array[Vertex],
  indices : Array[Int32],
  instances : Array[Instance],
  cast_shadow : Bool,
  transparent : Bool,
) -> Mesh {
  { vertices, indices, instances, cast_shadow, transparent, }
}

///|
pub fn Mesh::instance_count(self : Mesh) -> Int32 {
  self.instances.length()
}

///|
pub fn Mesh::is_transparent(self : Mesh) -> Bool {
  self.transparent
}
