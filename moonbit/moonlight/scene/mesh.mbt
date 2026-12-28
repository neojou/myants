///|
// `color` is the vertex color, corresponding to kool Attribute.COLORS.
pub(all) struct Vertex {
  position : @math.Vec3
  normal : @math.Vec3
  color : @math.Vec4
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
  material : @shader.Material?
}

///|
pub fn Mesh::new(
  vertices : Array[Vertex],
  indices : Array[Int32],
  instances : Array[Instance],
  cast_shadow : Bool,
  transparent : Bool,
  material~ : @shader.Material? = None,
) -> Mesh {
  { vertices, indices, instances, cast_shadow, transparent, material, }
}

///|
pub fn Mesh::material(self : Mesh) -> @shader.Material? {
  self.material
}

///|
pub fn Mesh::instance_count(self : Mesh) -> Int32 {
  self.instances.length()
}

///|
pub fn Mesh::is_transparent(self : Mesh) -> Bool {
  self.transparent
}

///|
pub fn Mesh::casts_shadow(self : Mesh) -> Bool {
  self.cast_shadow
}

///|
pub fn Mesh::vertex_count(self : Mesh) -> Int32 {
  self.vertices.length()
}

///|
pub fn Mesh::vertex(self : Mesh, index : Int32) -> Vertex {
  self.vertices[index]
}

///|
pub fn Mesh::index_count(self : Mesh) -> Int32 {
  self.indices.length()
}

///|
pub fn Mesh::index(self : Mesh, index : Int32) -> Int32 {
  self.indices[index]
}
