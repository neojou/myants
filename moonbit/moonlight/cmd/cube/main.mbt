///|
struct CubeApp {
  mut window : @macos.Window?
  mut session : @native.SurfaceSession?
  mut presented : Bool
  mut retries : Int32
}

///|
fn CubeApp::retry(
  self : CubeApp,
  event_loop : @macos.ActiveEventLoop,
  window : @macos.Window,
  reason : String,
) -> Unit {
  self.retries = self.retries + 1
  if self.retries == 1 {
    println("moonlight cube: waiting (\{reason})")
  }
  if self.retries > 60 {
    println(
      "moonlight cube: stopped after \{self.retries} attempts (\{reason})",
    )
    event_loop.exit()
  } else {
    window.request_redraw()
  }
}

///|
fn CubeApp::draw(self : CubeApp, event_loop : @macos.ActiveEventLoop) -> Unit {
  match self.window {
    None => ()
    Some(window) =>
      match self.session {
        None => ()
        Some(session) => {
          window.pre_present_notify()
          let size = window.surface_size()
          let color = @native.ClearColor::cube_background()
          try {
            let presented = session.present_cube(
              size.width(),
              size.height(),
              color,
            )
            self.session = Some(session)
            if presented {
              if !self.presented {
                println(
                  "moonlight cube: present returned. Dark gray RGB(0.15, 0.16, 0.18). Top yellow, right red, camera-facing face blue. Neo checks the pixels.",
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
pub impl @macos.ApplicationHandler for CubeApp with fn can_create_surfaces(
  self,
  event_loop,
) {
  let size = @dpi.LogicalSize::LogicalSize(800.0, 600.0)
  let attributes = @core.WindowAttributes::default()
    .with_title("moonlight cube")
    .with_inner_size(@dpi.Size::from_logical(size))
  let window : @macos.Window? = Some(event_loop.try_create_window(attributes)) catch {
    err => {
      println("moonlight cube: window: \{err}")
      event_loop.exit()
      None
    }
  }
  match window {
    None => ()
    Some(created) => {
      let view = created.content_view_handle() catch {
        err => {
          println("moonlight cube: view: \{err}")
          event_loop.exit()
          return
        }
      }
      let session = @native.SurfaceSession::attach(view) catch {
        err => {
          println("moonlight cube: device: \{err.message()}")
          event_loop.exit()
          return
        }
      }
      self.window = Some(created)
      self.session = Some(session)
      println(
        "moonlight cube: window is open. Dark gray background, colored cube. Close the window to quit.",
      )
      created.request_redraw()
    }
  }
}

///|
pub impl @macos.ApplicationHandler for CubeApp with fn window_event(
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
      println("moonlight cube: closed")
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
  })
}
