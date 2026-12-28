///|
test "orthographic camera keeps custom bounds when aspect is free" {
  let cam = @scene.OrthographicCamera::{
    left: -20.0,
    right: 20.0,
    bottom: -5.0,
    top: 5.0,
    near: 1.0,
    far: 8000.0,
    keep_aspect: false,
  }
  let proj = cam.projection(2.0)
  let expected = @math.Mat4::orthographic(-20.0, 20.0, -5.0, 5.0, 1.0, 8000.0)
  assert_eq(proj.approx_eq(expected), true)
  let fitted = @scene.OrthographicCamera::{
    left: -1.0,
    right: 1.0,
    bottom: -1.0,
    top: 1.0,
    near: 1.0,
    far: 3.0,
    keep_aspect: true,
  }
  let wide = fitted.projection(2.0)
  let wide_expected = @math.Mat4::orthographic(-2.0, 2.0, -1.0, 1.0, 1.0, 3.0)
  assert_eq(wide.approx_eq(wide_expected), true)
}

///|
test "scene stores a camera, lights, and mesh instances" {
  let scene = @scene.Scene::new("world")
  scene.set_camera(
    @scene.Camera::perspective(@scene.PerspectiveCamera::{
      fovy_rad: @math.rad(90.0),
      aspect: 1.0,
      near: 1.0,
      far: 3.0,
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
    @scene.Light::ambient(@scene.AmbientLight::{
      color: @math.Vec3::new(0.2, 0.2, 0.2),
      intensity: 1.0,
    }),
  )
  let mesh = @scene.Mesh::new(
    [
      @scene.Vertex::{
        position: @math.Vec3::new(0.0, 0.0, 0.0),
        normal: @math.Vec3::new(0.0, 1.0, 0.0),
        color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
      },
    ],
    [0],
    [
      @scene.Instance::{
        model: @math.Mat4::identity(),
        color: @math.Vec4::new(1.0, 0.0, 0.0, 1.0),
      },
      @scene.Instance::{
        model: @math.Mat4::translation(1.0, 0.0, 0.0),
        color: @math.Vec4::new(0.0, 1.0, 0.0, 1.0),
      },
    ],
    true,
    false,
  )
  let id = scene.add(scene.root(), "ants")
  scene.set_mesh(id, mesh)
  assert_eq(scene.light_count(), 2)
  match scene.light(0) {
    Directional(light) =>
      assert_eq(
        light.direction.approx_eq(@math.Vec3::new(0.0, -1.0, 0.0)),
        true,
      )
    _ => assert_eq(false, true)
  }
  match scene.mesh(id) {
    Some(stored) => assert_eq(stored.instance_count(), 2)
    None => assert_eq(false, true)
  }
  match scene.camera() {
    Perspective(cam) =>
      assert_eq((cam.fovy_rad - @math.rad(90.0)).abs() <= 0.00001, true)
    Orthographic(_) => assert_eq(false, true)
  }
}
