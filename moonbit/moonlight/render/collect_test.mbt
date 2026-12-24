///|
fn mesh(instances : Int32, transparent : Bool) -> @scene.Mesh {
  let items = []
  for _ in 0..<instances {
    items.push(@scene.Instance::{
      model: @math.Mat4::identity(),
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    })
  }
  @scene.Mesh::new([], [], items, false, transparent)
}

///|
fn at(scene : @scene.Scene, parent : Int32, name : String, z : Float) -> Int32 {
  let id = scene.add(parent, name)
  scene.set_transform(
    id,
    @scene.Transform::new(
      @math.Vec3::new(0.0, 0.0, z),
      @math.Quat::identity(),
      @math.Vec3::new(1.0, 1.0, 1.0),
    ),
  )
  id
}

///|
test "collect skips hidden nodes and sorts transparent draws far to near" {
  let scene = @scene.Scene::new("world")
  let hidden = at(scene, scene.root(), "hidden", 0.0)
  scene.set_mesh(hidden, mesh(4, false))
  scene.set_visible(hidden, false)
  let child = at(scene, hidden, "still-drawn", 0.0)
  scene.set_mesh(child, mesh(1, false))
  let near = at(scene, scene.root(), "near", 1.0)
  scene.set_mesh(near, mesh(1, true))
  let far = at(scene, scene.root(), "far", 5.0)
  scene.set_mesh(far, mesh(2, true))
  scene.update(0.016)
  let commands = @render.collect(scene)
  assert_eq(commands.length(), 5)
  match commands[0] {
    Begin(name) => assert_eq(name, "color")
    _ => assert_eq(false, true)
  }
  match commands[1] {
    Draw(key, instances, transparent) => {
      assert_eq(key, "opaque")
      assert_eq(instances, 1)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
  match commands[2] {
    Draw(key, instances, transparent) => {
      assert_eq(key, "transparent")
      assert_eq(instances, 2)
      assert_eq(transparent, true)
    }
    _ => assert_eq(false, true)
  }
  match commands[3] {
    Draw(_, instances, _) => assert_eq(instances, 1)
    _ => assert_eq(false, true)
  }
  match commands[4] {
    End => assert_eq(true, true)
    _ => assert_eq(false, true)
  }
}
