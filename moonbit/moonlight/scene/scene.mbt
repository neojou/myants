///|
struct NodeRec {
  name : String
  parent : Int32
  children : Array[Int32]
  mut transform : Transform
  mut world : @math.Mat4
  mut visible : Bool
  mut mesh : Mesh?
  updates : Array[(Float) -> Unit]
}

///|
// corresponds to kool 0.19.0 scene.Scene and scene.Node
// Nodes live in this scene and are addressed by integer id. The root id is 0.
pub struct Scene {
  nodes : Array[NodeRec]
  mut clear : @math.Vec4
  mut camera : Camera
  lights : Array[Light]
}

///|
pub fn Scene::new(name : String) -> Scene {
  let root = {
    name,
    parent: -1,
    children: [],
    transform: Transform::identity(),
    world: @math.Mat4::identity(),
    visible: true,
    mesh: None,
    updates: [],
  }
  {
    nodes: [root],
    clear: @math.Vec4::new(0.0, 0.0, 0.0, 1.0),
    camera: Camera::orthographic(OrthographicCamera::standard()),
    lights: [],
  }
}

///|
pub fn Scene::root(_self : Scene) -> Int32 {
  0
}

///|
pub fn Scene::clear_color(self : Scene) -> @math.Vec4 {
  self.clear
}

///|
pub fn Scene::add(self : Scene, parent : Int32, name : String) -> Int32 {
  let id = self.nodes.length()
  self.nodes.push({
    name,
    parent,
    children: [],
    transform: Transform::identity(),
    world: @math.Mat4::identity(),
    visible: true,
    mesh: None,
    updates: [],
  })
  self.nodes[parent].children.push(id)
  id
}

///|
pub fn Scene::set_transform(
  self : Scene,
  id : Int32,
  transform : Transform,
) -> Unit {
  self.nodes[id].transform = transform
}

///|
pub fn Scene::transform(self : Scene, id : Int32) -> Transform {
  self.nodes[id].transform
}

///|
pub fn Scene::world(self : Scene, id : Int32) -> @math.Mat4 {
  self.nodes[id].world
}

///|
pub fn Scene::set_visible(self : Scene, id : Int32, visible : Bool) -> Unit {
  self.nodes[id].visible = visible
}

///|
pub fn Scene::visible(self : Scene, id : Int32) -> Bool {
  self.nodes[id].visible
}

///|
pub fn Scene::name(self : Scene, id : Int32) -> String {
  self.nodes[id].name
}

///|
pub fn Scene::child_count(self : Scene, id : Int32) -> Int32 {
  self.nodes[id].children.length()
}

///|
pub fn Scene::child(self : Scene, id : Int32, index : Int32) -> Int32 {
  self.nodes[id].children[index]
}

///|
/// `None` for the root.
pub fn Scene::parent(self : Scene, id : Int32) -> Int32? {
  let parent = self.nodes[id].parent
  if parent < 0 {
    None
  } else {
    Some(parent)
  }
}

///|
// corresponds to kool 0.19.0 Node.onUpdate
pub fn Scene::on_update(
  self : Scene,
  id : Int32,
  callback : (Float) -> Unit,
) -> Unit {
  self.nodes[id].updates.push(callback)
}

///|
/// Calls each update, then recomputes world matrices from parent to child.
/// A callback that changes the local transform is visible in this frame.
pub fn Scene::update(self : Scene, dt : Float) -> Unit {
  self.update_node(0, dt, None)
}

///|
fn Scene::update_node(
  self : Scene,
  id : Int32,
  dt : Float,
  parent_world : @math.Mat4?,
) -> Unit {
  let callbacks = self.nodes[id].updates
  for i in 0..<callbacks.length() {
    callbacks[i](dt)
  }
  let local_matrix = self.nodes[id].transform.to_mat4()
  let world = match parent_world {
    None => local_matrix
    Some(parent) => parent.mul(local_matrix)
  }
  self.nodes[id].world = world
  let children = self.nodes[id].children
  for i in 0..<children.length() {
    self.update_node(children[i], dt, Some(world))
  }
}

///|
pub fn Scene::set_clear(self : Scene, color : @math.Vec4) -> Unit {
  self.clear = color
}

///|
pub fn Scene::set_camera(self : Scene, camera : Camera) -> Unit {
  self.camera = camera
}

///|
pub fn Scene::camera(self : Scene) -> Camera {
  self.camera
}

///|
pub fn Scene::add_light(self : Scene, light : Light) -> Unit {
  self.lights.push(light)
}

///|
pub fn Scene::light_count(self : Scene) -> Int32 {
  self.lights.length()
}

///|
pub fn Scene::light(self : Scene, index : Int32) -> Light {
  self.lights[index]
}

///|
pub fn Scene::set_mesh(self : Scene, id : Int32, mesh : Mesh) -> Unit {
  self.nodes[id].mesh = Some(mesh)
}

///|
pub fn Scene::mesh(self : Scene, id : Int32) -> Mesh? {
  self.nodes[id].mesh
}
