///|
fn caster(instances : Int32, casts : Bool) -> @scene.Mesh {
  let items = []
  for _ in 0..<instances {
    items.push(@scene.Instance::{
      model: @math.Mat4::identity(),
      color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    })
  }
  @scene.Mesh::new([], [], items, casts, false)
}

///|
fn fill(n : Int32) -> Array[Byte] {
  let bytes = []
  for _ in 0..<n {
    bytes.push((0).to_byte())
  }
  bytes
}

///|
test "simple shadow map is 2048 and a non positive size is rejected" {
  assert_eq(@shadow.ShadowMap::simple().size(), 2048)
  let mut accepted = false
  try {
    let _ = @shadow.ShadowMap::new(0)
    accepted = true
  } catch {
    err => assert_eq(err.message(), "shadow map size must be positive")
  }
  assert_eq(accepted, false)
}

///|
test "record backend stores one shadow pass and a cpu texture" {
  let scene = @scene.Scene::new("world")
  scene.add_light(
    @scene.Light::ambient(@scene.AmbientLight::{
      color: @math.Vec3::new(0.2, 0.2, 0.2),
      intensity: 1.0,
    }),
  )
  scene.add_light(
    @scene.Light::directional(@scene.DirectionalLight::{
      direction: @math.Vec3::new(0.0, -1.0, 0.0),
      color: @math.Vec3::new(1.0, 1.0, 1.0),
      intensity: 2.0,
    }),
  )
  scene.add_light(
    @scene.Light::directional(@scene.DirectionalLight::{
      direction: @math.Vec3::new(1.0, 0.0, 0.0),
      color: @math.Vec3::new(0.0, 0.0, 1.0),
      intensity: 1.0,
    }),
  )
  let hidden = scene.add(scene.root(), "hidden")
  scene.set_mesh(hidden, caster(4, true))
  scene.set_visible(hidden, false)
  let child = scene.add(hidden, "child")
  scene.set_mesh(child, caster(1, true))
  let decal = scene.add(scene.root(), "decal")
  scene.set_mesh(decal, caster(2, false))
  let body = scene.add(scene.root(), "body")
  scene.set_mesh(body, caster(3, true))
  let map = @shadow.ShadowMap::new(4)
  let tex = @texture.Texture2d::rgba8(
    "marker",
    1,
    1,
    fill(4),
    @texture.Sampler::clamp_nearest(),
  )
  let backend = @record.RecordBackend::new()
  backend.submit(tex.command())
  let shadow = @shadow.shadow_commands(scene, map)
  for i in 0..<shadow.length() {
    backend.submit(shadow[i])
  }
  assert_eq(backend.command_count(), 7)
  match backend.command(0) {
    CreateTexture(desc) => {
      assert_eq(desc.name, "marker")
      assert_eq(desc.format, "rgba8")
      assert_eq(desc.width, 1)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(1) {
    Begin(name) => assert_eq(name, "shadow")
    _ => assert_eq(false, true)
  }
  match backend.command(2) {
    Directional(direction, _, _) =>
      assert_eq(direction.approx_eq(@math.Vec3::new(0.0, -1.0, 0.0)), true)
    _ => assert_eq(false, true)
  }
  match backend.command(3) {
    CreateTexture(desc) => {
      assert_eq(desc.name, "shadow")
      assert_eq(desc.width, 4)
      assert_eq(desc.height, 4)
      assert_eq(desc.format, "depth24plus")
      assert_eq(desc.min_filter, "nearest")
      assert_eq(desc.address, "clamp")
    }
    _ => assert_eq(false, true)
  }
  match backend.command(4) {
    Draw(key, instances, transparent) => {
      assert_eq(key, "shadow")
      assert_eq(instances, 1)
      assert_eq(transparent, false)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(5) {
    Draw(key, instances, _) => {
      assert_eq(key, "shadow")
      assert_eq(instances, 3)
    }
    _ => assert_eq(false, true)
  }
  match backend.command(6) {
    End => assert_eq(true, true)
    _ => assert_eq(false, true)
  }
}

///|
test "shadow commands are empty without a directional light" {
  let scene = @scene.Scene::new("world")
  scene.add_light(
    @scene.Light::point(@scene.PointLight::{
      position: @math.Vec3::new(0.0, 1.0, 0.0),
      color: @math.Vec3::new(1.0, 1.0, 1.0),
      intensity: 1.0,
    }),
  )
  let commands = @shadow.shadow_commands(scene, @shadow.ShadowMap::simple())
  assert_eq(commands.length(), 0)
}
