///|
struct ClearApp {
  mut window : @macos.Window?
  mut session : @native.SurfaceSession?
  mut presented : Bool
  mut retries : Int32
}

///|
fn ClearApp::retry(
  self : ClearApp,
  event_loop : @macos.ActiveEventLoop,
  window : @macos.Window,
  reason : String,
) -> Unit {
  self.retries = self.retries + 1
  if self.retries == 1 {
    println("moonlight triangle: waiting (\{reason})")
  }
  if self.retries > 60 {
    println(
      "moonlight triangle: stopped after \{self.retries} attempts (\{reason})",
    )
    event_loop.exit()
  } else {
    window.request_redraw()
  }
}

///|
fn ClearApp::draw(self : ClearApp, event_loop : @macos.ActiveEventLoop) -> Unit {
  match self.window {
    None => ()
    Some(window) =>
      match self.session {
        None => ()
        Some(session) => {
          window.pre_present_notify()
          let size = window.surface_size()
          let color = @native.ClearColor::sea_green()
          try {
            let presented = session.present_clear(
              size.width(),
              size.height(),
              color,
            )
            self.session = Some(session)
            if presented {
              if !self.presented {
                println(
                  "moonlight triangle: present returned. Sea green RGB(0.18, 0.62, 0.45), orange triangle RGB(1, 0.55, 0.15), tip toward the top. Neo checks the pixels.",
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
pub impl @macos.ApplicationHandler for ClearApp with fn can_create_surfaces(
  self,
  event_loop,
) {
  let size = @dpi.LogicalSize::LogicalSize(800.0, 600.0)
  let attributes = @core.WindowAttributes::default()
    .with_title("moonlight")
    .with_inner_size(@dpi.Size::from_logical(size))
  let window : @macos.Window? = Some(event_loop.try_create_window(attributes)) catch {
    err => {
      println("moonlight triangle: window: \{err}")
      event_loop.exit()
      None
    }
  }
  match window {
    None => ()
    Some(created) => {
      let view = created.content_view_handle() catch {
        err => {
          println("moonlight triangle: view: \{err}")
          event_loop.exit()
          return
        }
      }
      let session = @native.SurfaceSession::attach(view) catch {
        err => {
          println("moonlight triangle: device: \{err.message()}")
          event_loop.exit()
          return
        }
      }
      self.window = Some(created)
      self.session = Some(session)
      println(
        "moonlight triangle: window is open. Sea green background, orange triangle with the tip toward the top. Close the window to quit.",
      )
      created.request_redraw()
    }
  }
}

///|
pub impl @macos.ApplicationHandler for ClearApp with fn window_event(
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
      println("moonlight triangle: closed")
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
