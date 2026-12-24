///|
pub suberror NativeError {
  NativeError(String)
}

///|
pub fn NativeError::message(self : NativeError) -> String {
  let NativeError(text) = self
  text
}

///|
fn explain(err : String) -> NativeError {
  NativeError(err)
}

///|
// Owns one wgpu surface bound to an AppKit NSView pointer.
// corresponds to kool 0.19.0 clearing the default framebuffer
pub struct SurfaceSession {
  instance : @wgpu.Instance
  adapter : @wgpu.Adapter
  device : @wgpu.Device
  queue : @wgpu.Queue
  surface : @wgpu.Surface
  mut width : UInt32
  mut height : UInt32
  ns_view : UInt64
  mut format : @wgpu.TextureFormat?
  mut shader : @wgpu.ShaderModule?
  mut pipeline : @wgpu.RenderPipeline?
}

///|
pub fn SurfaceSession::attach(
  ns_view : UInt64,
) -> SurfaceSession raise NativeError {
  if ns_view == 0UL {
    raise explain("NSView handle is zero")
  }
  try {
    let instance = @wgpu.Instance::create()
    let surface = instance.create_surface_macos_ns_view_u64(ns_view)
    let adapter = instance.request_adapter_sync_options_surface_u32(
      surface,
      feature_level_u32=@wgpu.FEATURE_LEVEL_CORE,
      backend_type_u32=@wgpu.BACKEND_TYPE_METAL,
    )
    let device = adapter.request_device_sync(instance)
    {
      instance,
      adapter,
      device,
      queue: device.queue(),
      surface,
      width: 0U,
      height: 0U,
      ns_view,
      format: None,
      shader: None,
      pipeline: None,
    }
  } catch {
    err => raise explain("\{err}")
  }
}

///|
fn pixels(value : Int32) -> UInt32? {
  if value <= 0 {
    None
  } else {
    Some(value.reinterpret_as_uint())
  }
}

///|
fn SurfaceSession::ensure(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
) -> Bool raise NativeError {
  match (pixels(width), pixels(height)) {
    (Some(w), Some(h)) => {
      if w != self.width || h != self.height {
        let usage = @wgpu.TextureUsage::from_u64(
          @wgpu.TEXTURE_USAGE_RENDER_ATTACHMENT,
        )
        let format = self.surface.configure_default(
          self.adapter,
          self.device,
          w,
          h,
          usage,
        )
        if format.to_u32() == 0U {
          raise explain("surface configure_default returned an empty format")
        }
        self.width = w
        self.height = h
        self.format = Some(format)
      }
      true
    }
    _ => false
  }
}

///|
// Returns false when the view has no positive size yet.
pub fn SurfaceSession::present_clear(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
) -> Bool raise NativeError {
  self.draw_clear(width, height, color) catch {
    err => raise explain("\{err}")
  }
}

///|
fn SurfaceSession::draw_clear(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
) -> Bool raise {
  self.surface.sync_macos_ns_view_layer_u64(self.ns_view)
  let ready = self.ensure(width, height)
  if !ready {
    return false
  }
  let frame = self.surface.get_current_texture_or_raise()
  let texture = frame.take_texture()
  frame.release()
  let view = texture.create_view()
  let encoder = self.device.create_command_encoder()
  let pass = encoder.begin_render_pass_color_clear(
    view,
    color.r,
    color.g,
    color.b,
    color.a,
  )
  self.ensure_pipeline()
  match self.pipeline {
    Some(pipeline) => {
      pass.set_pipeline(pipeline)
      pass.draw(3U, 1U, 0U, 0U)
    }
    None => ()
  }
  pass.end()
  pass.release()
  let command = encoder.finish()
  self.queue.submit_one(command)
  self.surface.present_or_raise()
  command.release()
  encoder.release()
  view.release()
  texture.release()
  true
}

///|
fn SurfaceSession::ensure_pipeline(self : SurfaceSession) -> Unit {
  match (self.format, self.pipeline) {
    (Some(format), None) => {
      let shader = self.device.create_shader_module_wgsl(triangle_shader())
      let pipeline = self.device.create_render_pipeline_color_format(
        shader, format,
      )
      self.shader = Some(shader)
      self.pipeline = Some(pipeline)
    }
    _ => ()
  }
}

///|
pub fn SurfaceSession::release(self : SurfaceSession) -> Unit {
  match self.pipeline {
    Some(pipeline) => pipeline.release()
    None => ()
  }
  match self.shader {
    Some(shader) => shader.release()
    None => ()
  }
  self.queue.release()
  self.device.release()
  self.adapter.release()
  self.surface.release()
  self.instance.release()
}
