///|
struct HelloApp {
  mut window : @macos.Window?
  mut session : @native.SurfaceSession?
  mut presented : Bool
  mut retries : Int32
  scene : @scene.Scene
  mut clock : @bench.Timestamp?
}

///|
fn HelloApp::retry(
  self : HelloApp,
  event_loop : @macos.ActiveEventLoop,
  window : @macos.Window,
  reason : String,
) -> Unit {
  self.retries = self.retries + 1
  if self.retries == 1 {
    println("moonlight hello: waiting (\{reason})")
  }
  if self.retries > 60 {
    println(
      "moonlight hello: stopped after \{self.retries} attempts (\{reason})",
    )
    event_loop.exit()
  } else {
    window.request_redraw()
  }
}

///|
fn HelloApp::step(self : HelloApp) -> Float {
  let now = @bench.monotonic_clock_start()
  let dt = match self.clock {
    None => {
      let zero : Float = 0.0
      zero
    }
    Some(previous) => {
      let seconds = @bench.monotonic_clock_end(previous) / 1000000.0
      Float::from_double(seconds)
    }
  }
  self.clock = Some(now)
  dt
}

///|
fn HelloApp::draw(self : HelloApp, event_loop : @macos.ActiveEventLoop) -> Unit {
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
          self.scene.update(self.step())
          let cube = self.scene.child(self.scene.root(), 0)
          let mesh = match self.scene.mesh(cube) {
            Some(mesh) => mesh
            None => {
              self.retry(event_loop, window, "cube mesh is missing")
              return
            }
          }
          let one : Float = 1.0
          let aspect = if height <= 0 {
            one
          } else {
            Float::from_double(width.to_double()) /
            Float::from_double(height.to_double())
          }
          let direction = match self.scene.light(0) {
            Directional(light) =>
              (light.direction, light.color, light.intensity)
            _ => {
              self.retry(event_loop, window, "directional light is missing")
              return
            }
          }
          let (light_direction, light_color, light_intensity) = direction
          try {
            let presented = session.present_hello(
              width,
              height,
              @native.ClearColor::cube_background(),
              @demo.hello_view_proj(aspect),
              self.scene.world(cube),
              light_direction,
              light_color,
              light_intensity,
              @demo.vertex_bytes(mesh),
              @demo.index_bytes(mesh),
              mesh.index_count(),
            )
            self.session = Some(session)
            if presented {
              if !self.presented {
                println(
                  "moonlight hello: present returned. Spinning cube, fixed camera. +Y red, +X cyan, +Z purple. Orbit, PBR highlights, and About are not in this build. Neo checks the pixels.",
                )
                self.presented = true
              }
              self.retries = 0
              window.request_redraw()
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
pub impl @macos.ApplicationHandler for HelloApp with fn can_create_surfaces(
  self,
  event_loop,
) {
  let size = @dpi.LogicalSize::LogicalSize(1280.0, 800.0)
  let attributes = @core.WindowAttributes::default()
    .with_title("moonlight hello")
    .with_inner_size(@dpi.Size::from_logical(size))
  let window : @macos.Window? = Some(event_loop.try_create_window(attributes)) catch {
    err => {
      println("moonlight hello: window: \{err}")
      event_loop.exit()
      None
    }
  }
  match window {
    None => ()
    Some(created) => {
      let view = created.content_view_handle() catch {
        err => {
          println("moonlight hello: view: \{err}")
          event_loop.exit()
          return
        }
      }
      let session = @native.SurfaceSession::attach(view) catch {
        err => {
          println("moonlight hello: device: \{err.message()}")
          event_loop.exit()
          return
        }
      }
      self.window = Some(created)
      self.session = Some(session)
      println(
        "moonlight hello: window is open. Dark gray background, spinning colored cube. Close the window to quit.",
      )
      created.request_redraw()
    }
  }
}

///|
pub impl @macos.ApplicationHandler for HelloApp with fn window_event(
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
      println("moonlight hello: closed")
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
fn main {
  let event_loop = @macos.EventLoop::EventLoop()
  event_loop.run_app({
    window: None,
    session: None,
    presented: false,
    retries: 0,
    scene: @demo.hello_scene(),
    clock: None,
  })
}
