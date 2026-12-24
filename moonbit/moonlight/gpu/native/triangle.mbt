///|
// Clip-space triangle. On this Metal color pipeline, positive clip Y is the
// top of the window. Tip is the first vertex. Color is orange RGB(1, 0.55, 0.15).
pub fn triangle_shader() -> String {
  let source =
    #|struct VSOut { @builtin(position) pos: vec4<f32> };
    #|
    #|@vertex
    #|fn vs_main(@builtin(vertex_index) vid: u32) -> VSOut {
    #|  var positions = array<vec2<f32>, 3>(
    #|    vec2<f32>(0.0, 0.55),
    #|    vec2<f32>(-0.55, -0.45),
    #|    vec2<f32>(0.55, -0.45),
    #|  );
    #|  var out: VSOut;
    #|  out.pos = vec4<f32>(positions[vid], 0.0, 1.0);
    #|  return out;
    #|}
    #|
    #|@fragment
    #|fn fs_main() -> @location(0) vec4<f32> {
    #|  return vec4<f32>(1.0, 0.55, 0.15, 1.0);
    #|}
  source
}
