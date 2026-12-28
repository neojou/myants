///|
fn colored(
  instances : Int32,
  transparent : Bool,
  material : @shader.Material,
) -> @scene.Mesh {
  let items = []
  for _ in 0..<instances {
    items.push(@scene.Instance::{
      model: @math.Mat4::identity(),
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    })
  }
  @scene.Mesh::new([], [], items, false, transparent, material=Some(material))
}

///|
test "record backend stores material keys and scene lights" {
  let scene = @scene.Scene::new("world")
  scene.add_light(
    @scene.Light::ambient(@scene.AmbientLight::{
      color: @math.Vec3::new(0.2, 0.2, 0.2),
      intensity: 1.0,
    }),
  )
  scene.add_light(
    @scene.Light::point(@scene.PointLight::{
      position: @math.Vec3::new(1.0, 2.0, 3.0),
      color: @math.Vec3::new(1.0, 0.0, 0.0),
      intensity: 4.0,
    }),
  )
  scene.add_light(
    @scene.Light::directional(@scene.DirectionalLight::{
      direction: @math.Vec3::new(0.0, -1.0, 0.0),
      color: @math.Vec3::new(1.0, 1.0, 1.0),
      intensity: 2.0,
    }),
  )
  let unlit = @shader.Material::unlit(@shader.Unlit::{
    base_color: @math.Vec4::new(1.0, 0.0, 0.0, 1.0),
  })
  let lit = @shader.Material::lit(@shader.Lit::{
    base_color: @math.Vec4::new(0.0, 1.0, 0.0, 1.0),
    roughness: 0.5,
    metallic: 0.0,
    emissive: @math.Vec3::new(0.0, 0.0, 0.0),
  })
  let solid = scene.add(scene.root(), "solid")
  scene.set_mesh(solid, colored(1, false, unlit))
  let glass = scene.add(scene.root(), "glass")
  scene.set_mesh(glass, colored(2, true, lit))
  scene.update(0.016)
  let backend = @record.RecordBackend::new()
  let commands = @render.collect(scene)
  for i in 0..<commands.length() {
    backend.submit(commands[i])
  }
  assert_eq(backend.command_count(), 6)
  match backend.command(0) {
    Begin(name) => assert_eq(name, "color")
    _ => assert_eq(false, true)
  }
  match backend.command(1) {
    Ambient(color, intensity) => {
      assert_eq(color.approx_eq(@math.Vec3::new(0.2, 0.2, 0.2)), true)
      let one : Float = 1.0
      assert_eq(intensity, one)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(2) {
    Directional(direction, color, intensity) => {
      assert_eq(direction.approx_eq(@math.Vec3::new(0.0, -1.0, 0.0)), true)
      assert_eq(color.approx_eq(@math.Vec3::new(1.0, 1.0, 1.0)), true)
      let two : Float = 2.0
      assert_eq(intensity, two)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(3) {
    Draw(key, instances, transparent) => {
      assert_eq(key, "unlit")
      assert_eq(instances, 1)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(4) {
    Draw(key, instances, transparent) => {
      assert_eq(key, "lit")
      assert_eq(instances, 2)
      assert_eq(transparent, true)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(5) {
    End => assert_eq(true, true)
    _ => assert_eq(false, true)
  }
}
