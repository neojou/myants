///|
// corresponds to kool 0.19.0 KslUnlitShader base color
pub(all) struct Unlit {
  base_color : @math.Vec4
}

///|
// corresponds to kool 0.19.0 KslPbrShader factors, stored as data, not KSL
pub(all) struct Lit {
  base_color : @math.Vec4
  roughness : Float
  metallic : Float
  emissive : @math.Vec3
}

///|
pub enum Material {
  Unlit(Unlit)
  Lit(Lit)
}

///|
pub fn Material::unlit(material : Unlit) -> Material {
  Unlit(material)
}

///|
pub fn Material::lit(material : Lit) -> Material {
  Lit(material)
}

///|
/// Stable for a material kind. Color and factors do not change the key.
pub fn pipeline_key(material : Material) -> String {
  match material {
    Unlit(_) => "unlit"
    Lit(_) => "lit"
  }
}
