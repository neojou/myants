///|
struct GlbApp {
  mut window : @macos.Window?
  mut session : @native.SurfaceSession?
  mut presented : Bool
  mut retries : Int32
  mesh : @scene.Mesh
  vertices : Bytes
  indices : Bytes
}

///|
fn[T] fail(text : String) -> T {
  println(text)
  @env.exit(1)
}

///|
fn argument_path() -> String? {
  let args = @env.args()
  for i in 1..<args.length() {
    let arg = args[i]
    if arg != "--" {
      return Some(arg)
    }
  }
  None
}

///|
async fn default_path() -> String {
  let candidates = [
    "kotlin/koolApp/assets/models/nature/leaf.glb", "../kotlin/koolApp/assets/models/nature/leaf.glb",
    "../../kotlin/koolApp/assets/models/nature/leaf.glb",
  ]
  for path in candidates {
    let found = @fs.exists(path) catch { _ => false }
    if found {
      return path
    }
  }
  candidates[0]
}

///|
// Fits the world-space bounds. The eye direction matches `hello_eye`.
fn frame_view_proj(mesh : @scene.Mesh, aspect : Float) -> @math.Mat4 {
  let first = mesh.vertex(0).position
  let mut min_x = first.x
  let mut min_y = first.y
  let mut min_z = first.z
  let mut max_x = first.x
  let mut max_y = first.y
  let mut max_z = first.z
  for i in 0..<mesh.vertex_count() {
    let point = mesh.vertex(i).position
    if point.x < min_x {
      min_x = point.x
    }
    if point.y < min_y {
      min_y = point.y
    }
    if point.z < min_z {
      min_z = point.z
    }
    if point.x > max_x {
      max_x = point.x
    }
    if point.y > max_y {
      max_y = point.y
    }
    if point.z > max_z {
      max_z = point.z
    }
  }
  let half : Float = 0.5
  let center = @math.Vec3::new(
    (min_x + max_x) * half,
    (min_y + max_y) * half,
    (min_z + max_z) * half,
  )
  let extent = @math.Vec3::new(max_x - min_x, max_y - min_y, max_z - min_z)
  let mut radius = extent.length() * half
  let tiny : Float = 0.00001
  if radius < tiny {
    let one : Float = 1.0
    radius = one
  }
  let fovy : Float = 45.0
  let two : Float = 2.0
  let tan_half = @stdmath.tanf(@math.rad(fovy) / two)
  let vertical = radius / tan_half
  let zero : Float = 0.0
  let safe_aspect = if aspect <= zero {
    let one : Float = 1.0
    one
  } else {
    aspect
  }
  let horizontal = radius / (tan_half * safe_aspect)
  let mut distance = vertical
  if horizontal > distance {
    distance = horizontal
  }
  let pad : Float = 1.2
  distance = distance * pad
  let eye = center + @demo.hello_eye().normalize().scale(distance)
  let gap = distance - radius
  let tenth : Float = 0.1
  let hundredth : Float = 0.01
  let near = if gap > tenth {
    tenth
  } else if gap > hundredth {
    gap * half
  } else {
    hundredth
  }
  let four : Float = 4.0
  let mut far = distance + radius * four
  let ten : Float = 10.0
  if far < near * ten {
    far = near * ten
  }
  let view = @math.Mat4::look_at(eye, center, @math.Vec3::new(0.0, 1.0, 0.0))
  @math.Mat4::perspective(@math.rad(fovy), safe_aspect, near, far).mul(view)
}

///|
fn GlbApp::retry(
  self : GlbApp,
  event_loop : @macos.ActiveEventLoop,
  window : @macos.Window,
  reason : String,
) -> Unit {
  self.retries = self.retries + 1
  if self.retries == 1 {
    println("moonlight glb: waiting (\{reason})")
  }
  if self.retries > 60 {
    println("moonlight glb: stopped after \{self.retries} attempts (\{reason})")
    event_loop.exit()
  } else {
    window.request_redraw()
  }
}

///|
fn GlbApp::draw(self : GlbApp, event_loop : @macos.ActiveEventLoop) -> Unit {
  match self.window {
    None => ()
    Some(window) =>
      match self.session {
        None => ()
        Some(session) => {
          window.pre_present_notify()
          let size = window.surface_size()
          let width = size.width()
          let height = size.height()
          let one : Float = 1.0
          let aspect = if height <= 0 {
            one
          } else {
            Float::from_double(width.to_double()) /
            Float::from_double(height.to_double())
          }
          let direction = @math.Vec3::new(-1.0, -1.0, -1.0)
          let color = @math.Vec3::new(1.0, 1.0, 1.0)
          let intensity : Float = 5.0
          try {
            let presented = session.present_hello(
              width,
              height,
              @native.ClearColor::cube_background(),
              frame_view_proj(self.mesh, aspect),
              @math.Mat4::identity(),
              direction,
              color,
              intensity,
              self.vertices,
              self.indices,
              self.mesh.index_count(),
            )
            self.session = Some(session)
            if presented {
              if !self.presented {
                println(
                  "moonlight glb: present returned. Static mesh, dark gray background. Neo checks the pixels.",
                )
                self.presented = true
              }
              self.retries = 0
            } else {
              self.retry(event_loop, window, "surface size is zero")
            }
          } catch {
            err => {
              self.session = Some(session)
              self.retry(event_loop, window, err.message())
            }
          }
        }
      }
  }
}

///|
pub impl @macos.ApplicationHandler for GlbApp with fn can_create_surfaces(
  self,
  event_loop,
) {
  let size = @dpi.LogicalSize::LogicalSize(800.0, 600.0)
  let attributes = @core.WindowAttributes::default()
    .with_title("moonlight glb")
    .with_inner_size(@dpi.Size::from_logical(size))
  let window : @macos.Window? = Some(event_loop.try_create_window(attributes)) catch {
    err => {
      println("moonlight glb: window: \{err}")
      event_loop.exit()
      None
    }
  }
  match window {
    None => ()
    Some(created) => {
      let view = created.content_view_handle() catch {
        err => {
          println("moonlight glb: view: \{err}")
          event_loop.exit()
          return
        }
      }
      let session = @native.SurfaceSession::attach(view) catch {
        err => {
          println("moonlight glb: device: \{err.message()}")
          event_loop.exit()
          return
        }
      }
      self.window = Some(created)
      self.session = Some(session)
      println("moonlight glb: window is open. Close the window to quit.")
      created.request_redraw()
    }
  }
}

///|
pub impl @macos.ApplicationHandler for GlbApp with fn window_event(
  self,
  event_loop,
  _window_id,
  event,
) {
  match event {
    CloseRequested => {
      match self.session {
        Some(session) => session.release()
        None => ()
      }
      self.session = None
      println("moonlight glb: closed")
      event_loop.exit()
    }
    SurfaceResized(_) =>
      match self.window {
        Some(window) => window.request_redraw()
        None => ()
      }
    RedrawRequested => self.draw(event_loop)
    _ => ()
  }
}

///|
async fn main {
  let path = match argument_path() {
    Some(path) => path
    None => default_path()
  }
  let bytes = @fs.read_binary(path) catch {
    _ => fail("moonlight glb: cannot read \{path}")
  }
  let doc = @assets.parse_glb(bytes) catch { err => fail(err.message()) }
  let mesh = doc.merged_mesh() catch { err => fail(err.message()) }
  println(
    "moonlight glb: \{path} vertices \{mesh.vertex_count()} indices \{mesh.index_count()}",
  )
  let event_loop = @macos.EventLoop::EventLoop()
  event_loop.run_app({
    window: None,
    session: None,
    presented: false,
    retries: 0,
    mesh,
    vertices: @demo.vertex_bytes(mesh),
    indices: @demo.index_bytes(mesh),
  })
}
