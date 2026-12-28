///|
struct GltfNode {
  name : String
  mesh : Int32?
  children : Array[Int32]
  translation : @math.Vec3
  rotation : @math.Quat
  scale : @math.Vec3
}

///|
priv struct GltfPrim {
  vertices : Array[@scene.Vertex]
  indices : Array[Int32]
  material : Int32?
  mode : Int32
}

///|
struct GltfMesh {
  primitives : Array[GltfPrim]
}

///|
struct GltfMaterial {
  name : String
  base_color : @math.Vec4
  metallic : Float
  roughness : Float
  double_sided : Bool
}

///|
// A parsed glTF document. Vertex and index counts are the sums of the
// POSITION and index accessors. Nodes stay in the file's hierarchy.
// `merged_mesh` bakes a copy; it does not change this document.
pub struct Document {
  nodes : Array[GltfNode]
  meshes : Array[GltfMesh]
  materials : Array[GltfMaterial]
  vertex_count : Int32
  index_count : Int32
}

///|
fn gltf_error(err : @moongltf.GltfError) -> AssetError {
  match err {
    InvalidMagic(_) => explain("invalid magic")
    UnsupportedVersion(_) => explain("unsupported version")
    Truncated(text) => explain("truncated: \{text}")
    MalformedJson(text) => explain("malformed json: \{text}")
    InvalidDataUri(text) => explain("invalid data uri: \{text}")
    InvalidAccessor(text) => explain("invalid accessor: \{text}")
    InvalidImage(text) => explain("invalid image: \{text}")
  }
}

///|
fn text_of(value : String?) -> String {
  match value {
    Some(text) => text
    None => ""
  }
}

///|
fn vec3_of(
  values : Array[Double],
  what : String,
) -> @math.Vec3 raise AssetError {
  if values.length() != 3 {
    raise explain("\{what} must have 3 components")
  }
  @math.Vec3::new(
    Float::from_double(values[0]),
    Float::from_double(values[1]),
    Float::from_double(values[2]),
  )
}

///|
fn quat_of(values : Array[Double]) -> @math.Quat raise AssetError {
  if values.length() != 4 {
    raise explain("rotation must have 4 components")
  }
  @math.Quat::new(
    Float::from_double(values[0]),
    Float::from_double(values[1]),
    Float::from_double(values[2]),
    Float::from_double(values[3]),
  )
}

///|
fn vec4_of(values : Array[Double]) -> @math.Vec4 raise AssetError {
  if values.length() != 4 {
    raise explain("base color must have 4 components")
  }
  @math.Vec4::new(
    Float::from_double(values[0]),
    Float::from_double(values[1]),
    Float::from_double(values[2]),
    Float::from_double(values[3]),
  )
}

///|
fn read_vec3(
  gltf : @moongltf.Gltf,
  index : Int32,
) -> Array[@math.Vec3] raise AssetError {
  let floats = @moongltf.read_accessor_f32(gltf, index) catch {
    err => raise gltf_error(err)
  }
  if floats.length() % 3 != 0 {
    raise explain("vector accessor is not a sequence of vec3")
  }
  let out : Array[@math.Vec3] = []
  let count = floats.length() / 3
  for i in 0..<count {
    let offset = i * 3
    out.push(
      @math.Vec3::new(floats[offset], floats[offset + 1], floats[offset + 2]),
    )
  }
  out
}

///|
fn fit_index(value : UInt32) -> Int32 raise AssetError {
  let limit : UInt32 = 2147483647
  if value > limit {
    raise explain("index does not fit in a signed 32-bit integer")
  }
  value.reinterpret_as_int()
}

///|
fn read_indices(
  gltf : @moongltf.Gltf,
  index : Int32,
) -> Array[Int32] raise AssetError {
  let raw = @moongltf.read_accessor_u32(gltf, index) catch {
    err => raise gltf_error(err)
  }
  let out : Array[Int32] = []
  for value in raw {
    out.push(fit_index(value))
  }
  out
}

///|
fn build_prim(
  gltf : @moongltf.Gltf,
  prim : @moongltf.Primitive,
  material_count : Int32,
) -> GltfPrim raise AssetError {
  let positions = match prim.attributes.get("POSITION") {
    Some(index) => read_vec3(gltf, index)
    None => raise explain("primitive is missing POSITION")
  }
  let normals = match prim.attributes.get("NORMAL") {
    Some(index) => read_vec3(gltf, index)
    None => {
      let filled : Array[@math.Vec3] = []
      for _ in 0..<positions.length() {
        filled.push(@math.Vec3::new(0.0, 0.0, 1.0))
      }
      filled
    }
  }
  if normals.length() != positions.length() {
    raise explain("normal count does not match positions")
  }
  let vertices : Array[@scene.Vertex] = []
  for i in 0..<positions.length() {
    vertices.push(@scene.Vertex::{
      position: positions[i],
      normal: normals[i],
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    })
  }
  let indices = match prim.indices {
    Some(index) => read_indices(gltf, index)
    None => []
  }
  let material = match prim.material {
    None => None
    Some(index) =>
      if index < 0 || index >= material_count {
        raise explain("primitive material index out of range")
      } else {
        Some(index)
      }
  }
  { vertices, indices, material, mode: prim.mode, }
}

///|
pub fn parse_glb(bytes : Bytes) -> Document raise AssetError {
  let gltf = @moongltf.load_glb(bytes.exact_view()) catch {
    err => raise gltf_error(err)
  }
  let node_count = gltf.nodes.length()
  let nodes : Array[GltfNode] = []
  for node in gltf.nodes {
    match node.mesh {
      Some(index) =>
        if index < 0 || index >= gltf.meshes.length() {
          raise explain("node mesh index out of range")
        }
      None => ()
    }
    let children : Array[Int32] = []
    for child in node.children {
      if child < 0 || child >= node_count {
        raise explain("node child index out of range")
      }
      children.push(child)
    }
    nodes.push({
      name: text_of(node.name),
      mesh: node.mesh,
      children,
      translation: vec3_of(node.translation, "translation"),
      rotation: quat_of(node.rotation),
      scale: vec3_of(node.scale, "scale"),
    })
  }
  let materials : Array[GltfMaterial] = []
  for material in gltf.materials {
    let pbr = material.pbr
    materials.push({
      name: text_of(material.name),
      base_color: vec4_of(pbr.base_color_factor),
      metallic: Float::from_double(pbr.metallic_factor),
      roughness: Float::from_double(pbr.roughness_factor),
      double_sided: material.double_sided,
    })
  }
  let meshes : Array[GltfMesh] = []
  let mut vertex_count : Int32 = 0
  let mut index_count : Int32 = 0
  let material_count = materials.length()
  for mesh in gltf.meshes {
    let primitives : Array[GltfPrim] = []
    for prim in mesh.primitives {
      let built = build_prim(gltf, prim, material_count)
      vertex_count = vertex_count + built.vertices.length()
      index_count = index_count + built.indices.length()
      primitives.push(built)
    }
    meshes.push({ primitives, })
  }
  { nodes, meshes, materials, vertex_count, index_count, }
}

///|
pub fn Document::node_count(self : Document) -> Int32 {
  self.nodes.length()
}

///|
pub fn Document::mesh_count(self : Document) -> Int32 {
  self.meshes.length()
}

///|
pub fn Document::material_count(self : Document) -> Int32 {
  self.materials.length()
}

///|
pub fn Document::vertex_count(self : Document) -> Int32 {
  self.vertex_count
}

///|
pub fn Document::index_count(self : Document) -> Int32 {
  self.index_count
}

///|
pub fn Document::node_name(self : Document, index : Int32) -> String {
  self.nodes[index].name
}

///|
pub fn Document::node_mesh(self : Document, index : Int32) -> Int32? {
  self.nodes[index].mesh
}

///|
pub fn Document::node_child_count(self : Document, index : Int32) -> Int32 {
  self.nodes[index].children.length()
}

///|
pub fn Document::node_child(
  self : Document,
  index : Int32,
  child : Int32,
) -> Int32 {
  self.nodes[index].children[child]
}

///|
pub fn Document::node_translation(self : Document, index : Int32) -> @math.Vec3 {
  self.nodes[index].translation
}

///|
pub fn Document::node_rotation(self : Document, index : Int32) -> @math.Quat {
  self.nodes[index].rotation
}

///|
pub fn Document::node_scale(self : Document, index : Int32) -> @math.Vec3 {
  self.nodes[index].scale
}

///|
pub fn Document::material_name(self : Document, index : Int32) -> String {
  self.materials[index].name
}

///|
pub fn Document::material_color(self : Document, index : Int32) -> @math.Vec4 {
  self.materials[index].base_color
}

///|
pub fn Document::material_metallic(self : Document, index : Int32) -> Float {
  self.materials[index].metallic
}

///|
pub fn Document::material_roughness(self : Document, index : Int32) -> Float {
  self.materials[index].roughness
}

///|
pub fn Document::material_double_sided(self : Document, index : Int32) -> Bool {
  self.materials[index].double_sided
}

///|
pub fn Document::primitive_vertex(
  self : Document,
  mesh : Int32,
  primitive : Int32,
  vertex : Int32,
) -> @scene.Vertex {
  self.meshes[mesh].primitives[primitive].vertices[vertex]
}

///|
pub fn Document::primitive_index(
  self : Document,
  mesh : Int32,
  primitive : Int32,
  index : Int32,
) -> Int32 {
  self.meshes[mesh].primitives[primitive].indices[index]
}

///|
fn copy_vertices(items : Array[@scene.Vertex]) -> Array[@scene.Vertex] {
  let out : Array[@scene.Vertex] = []
  for item in items {
    out.push(item)
  }
  out
}

///|
fn copy_indices(items : Array[Int32]) -> Array[Int32] {
  let out : Array[Int32] = []
  for item in items {
    out.push(item)
  }
  out
}

///|
fn clear_color(color : @math.Vec4) -> Bool {
  let one : Float = 1.0
  color.w < one
}

///|
// One primitive becomes one scene mesh. `instances` is the draw count.
// corresponds to kool 0.19.0 scene.MeshInstanceList
pub fn Document::instanced_mesh(
  self : Document,
  mesh : Int32,
  primitive : Int32,
  instances : Int32,
) -> @scene.Mesh raise AssetError {
  if mesh < 0 || mesh >= self.meshes.length() {
    raise explain("mesh index out of range")
  }
  let primitives = self.meshes[mesh].primitives
  if primitive < 0 || primitive >= primitives.length() {
    raise explain("primitive index out of range")
  }
  if instances < 0 {
    raise explain("instance count is negative")
  }
  let prim = primitives[primitive]
  if prim.mode != 4 {
    raise explain("primitive is not triangles")
  }
  let items : Array[@scene.Instance] = []
  for _ in 0..<instances {
    items.push(@scene.Instance::{
      model: @math.Mat4::identity(),
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    })
  }
  let material = match prim.material {
    None => None
    Some(index) => {
      let source = self.materials[index]
      Some(
        @shader.Material::lit({
          base_color: source.base_color,
          roughness: source.roughness,
          metallic: source.metallic,
          emissive: @math.Vec3::new(0.0, 0.0, 0.0),
        }),
      )
    }
  }
  let transparent = match material {
    Some(Lit(lit)) => clear_color(lit.base_color)
    _ => false
  }
  @scene.Mesh::new(
    copy_vertices(prim.vertices),
    copy_indices(prim.indices),
    items,
    true,
    transparent,
    material~,
  )
}

///|
fn local_matrix(node : GltfNode) -> @math.Mat4 {
  @math.Mat4::trs(node.translation, node.rotation.to_mat4(), node.scale)
}

///|
// Directions use w = 0, then normalize. Uniform scale matches `Scene::update_node`.
fn transform_normal(world : @math.Mat4, normal : @math.Vec3) -> @math.Vec3 {
  let turned = world.transform_vec4(
    @math.Vec4::new(normal.x, normal.y, normal.z, 0.0),
  )
  @math.Vec3::new(turned.x, turned.y, turned.z).normalize()
}

///|
fn Document::append_primitive(
  self : Document,
  prim : GltfPrim,
  world : @math.Mat4,
  vertices : Array[@scene.Vertex],
  indices : Array[Int32],
) -> Unit {
  if prim.mode != 4 || prim.indices.length() == 0 {
    return
  }
  let color = match prim.material {
    None => @math.Vec4::new(1.0, 1.0, 1.0, 1.0)
    Some(index) => self.materials[index].base_color
  }
  let base = vertices.length()
  for vertex in prim.vertices {
    vertices.push({
      position: world.transform_point(vertex.position),
      normal: transform_normal(world, vertex.normal),
      color,
    })
  }
  for index in prim.indices {
    indices.push(index + base)
  }
}

///|
fn Document::merge_node(
  self : Document,
  id : Int32,
  parent : @math.Mat4,
  vertices : Array[@scene.Vertex],
  indices : Array[Int32],
  seen : Array[Bool],
) -> Unit {
  if seen[id] {
    return
  }
  seen[id] = true
  let node = self.nodes[id]
  let world = parent.mul(local_matrix(node))
  match node.mesh {
    None => ()
    Some(mesh) =>
      for prim in self.meshes[mesh].primitives {
        self.append_primitive(prim, world, vertices, indices)
      }
  }
  for child in node.children {
    self.merge_node(child, world, vertices, indices, seen)
  }
}

///|
// Concatenate every triangle primitive in world space.
// Roots are nodes that are not a child. Vertex color is the material base color.
pub fn Document::merged_mesh(self : Document) -> @scene.Mesh raise AssetError {
  let vertices : Array[@scene.Vertex] = []
  let indices : Array[Int32] = []
  let seen : Array[Bool] = []
  let child : Array[Bool] = []
  for _ in 0..<self.nodes.length() {
    seen.push(false)
    child.push(false)
  }
  for node in self.nodes {
    for id in node.children {
      child[id] = true
    }
  }
  let root = @math.Mat4::identity()
  for id in 0..<self.nodes.length() {
    if !child[id] {
      self.merge_node(id, root, vertices, indices, seen)
    }
  }
  if indices.length() == 0 {
    raise explain("merged mesh has no triangles")
  }
  let instances : Array[@scene.Instance] = [
    {
      model: @math.Mat4::identity(),
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    },
  ]
  @scene.Mesh::new(vertices, indices, instances, true, false)
}
