///|
// Fixed pose of kool 0.19.0 defaultOrbitCamera: yaw 20°, pitch −30°, distance 4.
// Yaw is about +Y, then pitch about +X. The eye is not moved by the mouse here.
pub fn hello_eye() -> @math.Vec3 {
  let yaw = @math.Quat::from_axis_angle(
    @math.Vec3::new(0.0, 1.0, 0.0),
    @math.rad(20.0),
  )
  let pitch = @math.Quat::from_axis_angle(
    @math.Vec3::new(1.0, 0.0, 0.0),
    @math.rad(-30.0),
  )
  let distance : Float = 4.0
  yaw.rotate(pitch.rotate(@math.Vec3::new(0.0, 0.0, distance)))
}

///|
pub fn hello_camera(aspect : Float) -> @scene.Camera {
  let fovy : Float = 45.0
  @scene.Camera::perspective(@scene.PerspectiveCamera::{
    fovy_rad: @math.rad(fovy),
    aspect,
    near: 0.1,
    far: 100.0,
  })
}

///|
pub fn hello_view_proj(aspect : Float) -> @math.Mat4 {
  let view = @math.Mat4::look_at(
    hello_eye(),
    @math.Vec3::new(0.0, 0.0, 0.0),
    @math.Vec3::new(0.0, 1.0, 0.0),
  )
  hello_camera(aspect).projection(aspect).mul(view)
}

///|
// corresponds to kool 0.19.0 Hello World: one colored cube, one directional light.
// Orbit controls and the About panel are not part of this scene.
pub fn hello_scene() -> @scene.Scene {
  let scene = @scene.Scene::new("hello")
  scene.set_clear(@math.Vec4::new(0.15, 0.16, 0.18, 1.0))
  let aspect : Float = 1.6
  scene.set_camera(hello_camera(aspect))
  scene.add_light(
    @scene.Light::directional(@scene.DirectionalLight::{
      direction: @math.Vec3::new(-1.0, -1.0, -1.0),
      color: @math.Vec3::new(1.0, 1.0, 1.0),
      intensity: 5.0,
    }),
  )
  let cube = scene.add(scene.root(), "cube")
  scene.set_mesh(cube, colored_cube_mesh())
  let zero : Float = 0.0
  let angle = [zero]
  scene.on_update(cube, fn(dt) {
    let speed : Float = 45.0
    angle[0] = angle[0] + @math.rad(speed) * dt
    scene.set_transform(
      cube,
      @scene.Transform::new(
        @math.Vec3::new(0.0, 0.0, 0.0),
        @math.Quat::from_axis_angle(@math.Vec3::new(1.0, 0.0, 0.0), angle[0]),
        @math.Vec3::new(1.0, 1.0, 1.0),
      ),
    )
  })
  scene
}
