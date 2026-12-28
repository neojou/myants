///|
// Unit cube in clip space after `cube_mvp`. Positions and face colors live in
// the shader because `create_render_pipeline_color_format_entries` has no
// vertex buffer. The MVP uniform is uploaded each frame.
// Face colors: +Y yellow, -Y gray, +X red, -X green, +Z blue, -Z orange.
pub fn cube_shader() -> String {
  let source =
    #|struct VSOut {
    #|  @builtin(position) pos : vec4<f32>,
    #|  @location(0) color : vec3<f32>,
    #|}
    #|
    #|struct Camera {
    #|  mvp : mat4x4<f32>,
    #|}
    #|
    #|@group(0) @binding(0)
    #|var<uniform> camera : Camera;
    #|
    #|@vertex
    #|fn vs_main(@builtin(vertex_index) vid : u32) -> VSOut {
    #|  var corners = array<vec3<f32>, 8>(
    #|    vec3<f32>(-0.5, -0.5, -0.5),
    #|    vec3<f32>( 0.5, -0.5, -0.5),
    #|    vec3<f32>( 0.5,  0.5, -0.5),
    #|    vec3<f32>(-0.5,  0.5, -0.5),
    #|    vec3<f32>(-0.5, -0.5,  0.5),
    #|    vec3<f32>( 0.5, -0.5,  0.5),
    #|    vec3<f32>( 0.5,  0.5,  0.5),
    #|    vec3<f32>(-0.5,  0.5,  0.5),
    #|  );
    #|  var indices = array<u32, 36>(
    #|    5u, 1u, 2u, 5u, 2u, 6u,
    #|    4u, 0u, 3u, 4u, 3u, 7u,
    #|    7u, 6u, 2u, 7u, 2u, 3u,
    #|    4u, 5u, 1u, 4u, 1u, 0u,
    #|    4u, 5u, 6u, 4u, 6u, 7u,
    #|    1u, 0u, 3u, 1u, 3u, 2u,
    #|  );
    #|  var colors = array<vec3<f32>, 6>(
    #|    vec3<f32>(1.0, 0.0, 0.0),
    #|    vec3<f32>(0.0, 1.0, 0.0),
    #|    vec3<f32>(1.0, 1.0, 0.0),
    #|    vec3<f32>(0.55, 0.55, 0.55),
    #|    vec3<f32>(0.0, 0.0, 1.0),
    #|    vec3<f32>(1.0, 0.55, 0.15),
    #|  );
    #|  var out : VSOut;
    #|  out.pos = camera.mvp * vec4<f32>(corners[indices[vid]], 1.0);
    #|  out.color = colors[vid / 6u];
    #|  return out;
    #|}
    #|
    #|@fragment
    #|fn fs_main(in : VSOut) -> @location(0) vec4<f32> {
    #|  return vec4<f32>(in.color, 1.0);
    #|}
  source
}

///|
// `math` maps world +Y to NDC -1. On this Metal color pipeline, positive clip
// Y is the top of the window, so negate the Y row before upload.
pub fn flip_clip_y(mvp : @math.Mat4) -> @math.Mat4 {
  @math.Mat4::new(
    mvp.m00,
    mvp.m01,
    mvp.m02,
    mvp.m03,
    -mvp.m10,
    -mvp.m11,
    -mvp.m12,
    -mvp.m13,
    mvp.m20,
    mvp.m21,
    mvp.m22,
    mvp.m23,
    mvp.m30,
    mvp.m31,
    mvp.m32,
    mvp.m33,
  )
}

///|
// corresponds to kool 0.19.0 Mat4f.lookAt then perspective.
// Eye (1.6, 1.2, 2.2), target origin, up +Y. Model is identity.
pub fn cube_mvp(aspect : Float) -> @math.Mat4 {
  let eye = @math.Vec3::new(1.6, 1.2, 2.2)
  let view = @math.Mat4::look_at(
    eye,
    @math.Vec3::new(0.0, 0.0, 0.0),
    @math.Vec3::new(0.0, 1.0, 0.0),
  )
  let fovy : Float = 45.0
  let near : Float = 0.1
  let far : Float = 20.0
  let proj = @math.Mat4::perspective(@math.rad(fovy), aspect, near, far)
  proj.mul(view)
}

///|
fn f32_le_bytes(value : Float) -> Array[Byte] {
  let bits : UInt32 = value.reinterpret_as_int().reinterpret_as_uint()
  [
    (bits & 0xFF).to_byte(),
    ((bits >> 8) & 0xFF).to_byte(),
    ((bits >> 16) & 0xFF).to_byte(),
    ((bits >> 24) & 0xFF).to_byte(),
  ]
}

///|
// Column-major bytes for a WGSL `mat4x4<f32>` uniform.
pub fn mat4_column_major_bytes(mvp : @math.Mat4) -> Bytes {
  let floats = mvp.to_column_major()
  let out : Array[Byte] = []
  for i in 0..<floats.length() {
    let piece = f32_le_bytes(floats[i])
    for b in 0..<piece.length() {
      out.push(piece[b])
    }
  }
  Bytes::from_array(out)
}
