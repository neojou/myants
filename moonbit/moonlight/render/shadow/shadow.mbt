///|
pub suberror ShadowError {
  ShadowError(String)
}

///|
pub fn ShadowError::message(self : ShadowError) -> String {
  let ShadowError(text) = self
  text
}

///|
fn explain(text : String) -> ShadowError {
  ShadowError(text)
}

///|
// corresponds to kool 0.19.0 util.SimpleShadowMap
// One depth map for the first directional light. This pass records commands only.
pub struct ShadowMap {
  size : Int32
}

///|
pub fn ShadowMap::simple() -> ShadowMap {
  { size: 2048, }
}

///|
pub fn ShadowMap::new(size : Int32) -> ShadowMap raise ShadowError {
  if size <= 0 {
    raise explain("shadow map size must be positive")
  }
  { size, }
}

///|
pub fn ShadowMap::size(self : ShadowMap) -> Int32 {
  self.size
}

///|
fn first_directional(scene : @scene.Scene) -> @scene.DirectionalLight? {
  let count = scene.light_count()
  for i in 0..<count {
    match scene.light(i) {
      Directional(light) => return Some(light)
      _ => ()
    }
  }
  None
}

///|
fn append_casters(
  scene : @scene.Scene,
  id : Int32,
  commands : Array[@gpu.Command],
) -> Unit {
  if scene.visible(id) {
    match scene.mesh(id) {
      Some(mesh) =>
        if mesh.casts_shadow() {
          commands.push(
            @gpu.Command::draw(
              "shadow",
              mesh.instance_count(),
              mesh.is_transparent(),
            ),
          )
        }
      None => ()
    }
  }
  let child_count = scene.child_count(id)
  for i in 0..<child_count {
    append_casters(scene, scene.child(id, i), commands)
  }
}

///|
/// No directional light yields no commands. Extra directional lights are ignored.
/// A hidden node is omitted. Its children are still visited.
pub fn shadow_commands(
  scene : @scene.Scene,
  map : ShadowMap,
) -> Array[@gpu.Command] {
  match first_directional(scene) {
    None => []
    Some(light) => {
      let commands = [@gpu.Command::begin("shadow")]
      commands.push(
        @gpu.Command::directional(light.direction, light.color, light.intensity),
      )
      commands.push(
        @gpu.Command::create_texture({
          name: "shadow",
          width: map.size,
          height: map.size,
          format: "depth24plus",
          min_filter: "nearest",
          mag_filter: "nearest",
          address: "clamp",
        }),
      )
      append_casters(scene, scene.root(), commands)
      commands.push(@gpu.Command::end())
      commands
    }
  }
}
