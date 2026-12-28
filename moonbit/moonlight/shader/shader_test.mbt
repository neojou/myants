///|
test "pipeline key follows the material kind" {
  let red = @shader.Material::unlit(@shader.Unlit::{
    base_color: @math.Vec4::new(1.0, 0.0, 0.0, 1.0),
  })
  let blue = @shader.Material::unlit(@shader.Unlit::{
    base_color: @math.Vec4::new(0.0, 0.0, 1.0, 1.0),
  })
  let rough = @shader.Material::lit(@shader.Lit::{
    base_color: @math.Vec4::new(1.0, 1.0, 1.0, 1.0),
    roughness: 0.8,
    metallic: 0.0,
    emissive: @math.Vec3::new(0.0, 0.0, 0.0),
  })
  let metal = @shader.Material::lit(@shader.Lit::{
    base_color: @math.Vec4::new(0.7, 0.7, 0.7, 1.0),
    roughness: 0.2,
    metallic: 1.0,
    emissive: @math.Vec3::new(0.1, 0.0, 0.0),
  })
  assert_eq(@shader.pipeline_key(red), "unlit")
  assert_eq(@shader.pipeline_key(blue), "unlit")
  assert_eq(@shader.pipeline_key(rough), "lit")
  assert_eq(@shader.pipeline_key(metal), "lit")
  assert_eq(@shader.pipeline_key(red) == @shader.pipeline_key(rough), false)
}

///|
test "shader sources name their entry points" {
  let unlit = @shader.unlit_shader()
  let lit = @shader.lit_shader()
  assert_eq(unlit.contains("fn vs_main"), true)
  assert_eq(unlit.contains("fn fs_main"), true)
  assert_eq(lit.contains("fn vs_main"), true)
  assert_eq(lit.contains("ambient"), true)
  assert_eq(lit.contains("direction"), true)
  assert_eq(unlit == lit, false)
}
