///|
// corresponds to kool 0.19.0 scene.OrthographicCamera
pub(all) struct OrthographicCamera {
  left : Float
  right : Float
  bottom : Float
  top : Float
  near : Float
  far : Float
  keep_aspect : Bool
}

///|
pub fn OrthographicCamera::standard() -> OrthographicCamera {
  {
    left: -1.0,
    right: 1.0,
    bottom: -1.0,
    top: 1.0,
    near: 0.1,
    far: 100.0,
    keep_aspect: false,
  }
}

///|
/// When `keep_aspect` is true, left and right are resized around their center
/// so the width matches `viewport_aspect * (top - bottom)`.
pub fn OrthographicCamera::projection(
  self : OrthographicCamera,
  viewport_aspect : Float,
) -> @math.Mat4 {
  let two : Float = 2.0
  if self.keep_aspect {
    let height = self.top - self.bottom
    let width = viewport_aspect * height
    let center = (self.left + self.right) / two
    let half = width / two
    @math.Mat4::orthographic(
      center - half,
      center + half,
      self.bottom,
      self.top,
      self.near,
      self.far,
    )
  } else {
    @math.Mat4::orthographic(
      self.left,
      self.right,
      self.bottom,
      self.top,
      self.near,
      self.far,
    )
  }
}

///|
// corresponds to kool 0.19.0 scene.PerspectiveCamera
pub(all) struct PerspectiveCamera {
  fovy_rad : Float
  aspect : Float
  near : Float
  far : Float
}

///|
pub fn PerspectiveCamera::projection(self : PerspectiveCamera) -> @math.Mat4 {
  @math.Mat4::perspective(self.fovy_rad, self.aspect, self.near, self.far)
}

///|
pub enum Camera {
  Perspective(PerspectiveCamera)
  Orthographic(OrthographicCamera)
}

///|
pub fn Camera::perspective(cam : PerspectiveCamera) -> Camera {
  Perspective(cam)
}

///|
pub fn Camera::orthographic(cam : OrthographicCamera) -> Camera {
  Orthographic(cam)
}

///|
pub fn Camera::projection(self : Camera, viewport_aspect : Float) -> @math.Mat4 {
  match self {
    Perspective(cam) => cam.projection()
    Orthographic(cam) => cam.projection(viewport_aspect)
  }
}
