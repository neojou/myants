///|
priv struct SortKey {
  depth : Float
  command : @gpu.Command
}

///|
fn farther(items : Array[SortKey]) -> Unit {
  let count = items.length()
  for i in 1..<count {
    let mut slot = i
    while slot > 0 && items[slot].depth > items[slot - 1].depth {
      let current = items[slot]
      items[slot] = items[slot - 1]
      items[slot - 1] = current
      slot = slot - 1
    }
  }
}

///|
fn walk(
  scene : @scene.Scene,
  id : Int32,
  solid : Array[@gpu.Command],
  transparent : Array[SortKey],
) -> Unit {
  if scene.visible(id) {
    match scene.mesh(id) {
      Some(mesh) => {
        let key = match mesh.material() {
          Some(material) => @shader.pipeline_key(material)
          None => if mesh.is_transparent() { "transparent" } else { "opaque" }
        }
        let command = @gpu.Command::draw(
          key,
          mesh.instance_count(),
          mesh.is_transparent(),
        )
        if mesh.is_transparent() {
          transparent.push({ depth: scene.world(id).m23, command, })
        } else {
          solid.push(command)
        }
      }
      None => ()
    }
  }
  // Children stay reachable when a parent is hidden.
  let child_count = child_count(scene, id)
  for i in 0..<child_count {
    walk(scene, child_at(scene, id, i), solid, transparent)
  }
}

///|
fn child_count(scene : @scene.Scene, id : Int32) -> Int32 {
  scene.child_count(id)
}

///|
fn child_at(scene : @scene.Scene, id : Int32, index : Int32) -> Int32 {
  scene.child(id, index)
}

///|
// Directional and ambient lights are recorded in scene order.
// Point lights stay on the scene and are not commands in this pass.
fn append_lights(scene : @scene.Scene, commands : Array[@gpu.Command]) -> Unit {
  let count = scene.light_count()
  for i in 0..<count {
    match scene.light(i) {
      Directional(light) =>
        commands.push(
          @gpu.Command::directional(
            light.direction,
            light.color,
            light.intensity,
          ),
        )
      Ambient(light) =>
        commands.push(@gpu.Command::ambient(light.color, light.intensity))
      Point(_) => ()
    }
  }
}

///|
/// Opaque draws keep tree order. Transparent draws are far to near by world Z.
/// A hidden node is omitted. Its children are still visited.
// corresponds to kool 0.19.0 pipeline.RenderPass draw collection
pub fn collect(scene : @scene.Scene) -> Array[@gpu.Command] {
  let solid = []
  let transparent : Array[SortKey] = []
  walk(scene, scene.root(), solid, transparent)
  farther(transparent)
  let commands = [@gpu.Command::begin("color")]
  append_lights(scene, commands)
  for i in 0..<solid.length() {
    commands.push(solid[i])
  }
  for i in 0..<transparent.length() {
    commands.push(transparent[i].command)
  }
  commands.push(@gpu.Command::end())
  commands
}
