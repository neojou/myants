///|
// kool 0.19.0 CubeProps.colored() uses MdColor tone 500 converted with toLinear().
// Face order in that list is top, bottom, left, right, front, back.
fn md(r : Float, g : Float, b : Float) -> @math.Vec4 {
  @math.Vec4::new(r, g, b, 1.0)
}

///|
fn red() -> @math.Vec4 {
  md(0.90466117, 0.05612849, 0.03688945)
}

///|
fn amber() -> @math.Vec4 {
  md(1.0, 0.53327640, 0.00212469)
}

///|
fn indigo() -> @math.Vec4 {
  md(0.04970657, 0.08228271, 0.46207700)
}

///|
fn cyan() -> @math.Vec4 {
  md(0.0, 0.50288646, 0.65837482)
}

///|
fn purple() -> @math.Vec4 {
  md(0.33245154, 0.02028856, 0.43415364)
}

///|
fn green() -> @math.Vec4 {
  md(0.07227185, 0.42869050, 0.08021982)
}

///|
fn corner(x : Float, y : Float, z : Float) -> @math.Vec3 {
  @math.Vec3::new(x, y, z)
}

///|
fn push_face(
  vertices : Array[@scene.Vertex],
  indices : Array[Int32],
  a : @math.Vec3,
  b : @math.Vec3,
  c : @math.Vec3,
  d : @math.Vec3,
  normal : @math.Vec3,
  color : @math.Vec4,
) -> Unit {
  let base = vertices.length()
  vertices.push({ position: a, normal, color, })
  vertices.push({ position: b, normal, color, })
  vertices.push({ position: c, normal, color, })
  vertices.push({ position: d, normal, color, })
  indices.push(base)
  indices.push(base + 1)
  indices.push(base + 2)
  indices.push(base)
  indices.push(base + 2)
  indices.push(base + 3)
}

///|
// Unit cube, 24 vertices. Colors are the linear Material colors above.
// corresponds to kool 0.19.0 cube { colored() }, not its generator.
pub fn colored_cube_mesh() -> @scene.Mesh {
  let vertices : Array[@scene.Vertex] = []
  let indices : Array[Int32] = []
  let half : Float = 0.5
  let x = half
  push_face(
    vertices,
    indices,
    corner(-x, -x, x),
    corner(x, -x, x),
    corner(x, x, x),
    corner(-x, x, x),
    @math.Vec3::new(0.0, 0.0, 1.0),
    purple(),
  )
  push_face(
    vertices,
    indices,
    corner(x, -x, -x),
    corner(x, x, -x),
    corner(x, x, x),
    corner(x, -x, x),
    @math.Vec3::new(1.0, 0.0, 0.0),
    cyan(),
  )
  push_face(
    vertices,
    indices,
    corner(-x, x, -x),
    corner(x, x, -x),
    corner(x, -x, -x),
    corner(-x, -x, -x),
    @math.Vec3::new(0.0, 0.0, -1.0),
    green(),
  )
  push_face(
    vertices,
    indices,
    corner(-x, -x, x),
    corner(-x, x, x),
    corner(-x, x, -x),
    corner(-x, -x, -x),
    @math.Vec3::new(-1.0, 0.0, 0.0),
    indigo(),
  )
  push_face(
    vertices,
    indices,
    corner(-x, x, x),
    corner(x, x, x),
    corner(x, x, -x),
    corner(-x, x, -x),
    @math.Vec3::new(0.0, 1.0, 0.0),
    red(),
  )
  push_face(
    vertices,
    indices,
    corner(-x, -x, -x),
    corner(x, -x, -x),
    corner(x, -x, x),
    corner(-x, -x, x),
    @math.Vec3::new(0.0, -1.0, 0.0),
    amber(),
  )
  let white = @math.Vec4::new(1.0, 1.0, 1.0, 1.0)
  let lit = @shader.Material::lit(@shader.Lit::{
    base_color: white,
    roughness: 0.25,
    metallic: 0.0,
    emissive: @math.Vec3::new(0.0, 0.0, 0.0),
  })
  @scene.Mesh::new(
    vertices,
    indices,
    [@scene.Instance::{ model: @math.Mat4::identity(), color: white, }],
    true,
    false,
    material=Some(lit),
  )
}
