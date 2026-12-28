///|
/// Unlit WGSL source. The record backend does not compare this text.
pub fn unlit_shader() -> String {
  let source =
    #|struct VSOut {
    #|  @builtin(position) pos : vec4<f32>,
    #|  @location(0) color : vec4<f32>,
    #|}
    #|
    #|@vertex
    #|fn vs_main(@location(0) pos : vec3<f32>, @location(1) color : vec4<f32>) -> VSOut {
    #|  var out : VSOut;
    #|  out.pos = vec4<f32>(pos, 1.0);
    #|  out.color = color;
    #|  return out;
    #|}
    #|
    #|@fragment
    #|fn fs_main(in : VSOut) -> @location(0) vec4<f32> {
    #|  return in.color;
    #|}
  source
}

///|
/// Forward lit WGSL source. One ambient color and one directional light.
/// The record backend does not compare this text.
pub fn lit_shader() -> String {
  let source =
    #|struct VSOut {
    #|  @builtin(position) pos : vec4<f32>,
    #|  @location(0) normal : vec3<f32>,
    #|  @location(1) color : vec4<f32>,
    #|}
    #|
    #|struct Lights {
    #|  ambient : vec3<f32>,
    #|  direction : vec3<f32>,
    #|  color : vec3<f32>,
    #|}
    #|
    #|@group(0) @binding(0)
    #|var<uniform> lights : Lights;
    #|
    #|@vertex
    #|fn vs_main(@location(0) pos : vec3<f32>, @location(1) normal : vec3<f32>, @location(2) color : vec4<f32>) -> VSOut {
    #|  var out : VSOut;
    #|  out.pos = vec4<f32>(pos, 1.0);
    #|  out.normal = normal;
    #|  out.color = color;
    #|  return out;
    #|}
    #|
    #|@fragment
    #|fn fs_main(in : VSOut) -> @location(0) vec4<f32> {
    #|  let n = normalize(in.normal);
    #|  let ndotl = max(dot(n, -normalize(lights.direction)), 0.0);
    #|  let lit = in.color.rgb * (lights.ambient + lights.color * ndotl);
    #|  return vec4<f32>(lit, in.color.a);
    #|}
  source
}
