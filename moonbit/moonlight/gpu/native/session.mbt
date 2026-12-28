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
  mut cube_shader : @wgpu.ShaderModule?
  mut cube_pipeline : @wgpu.RenderPipeline?
  mut cube_layout : @wgpu.BindGroupLayout?
  mut cube_group : @wgpu.BindGroup?
  mut cube_uniform : @wgpu.Buffer?
  mut depth : @wgpu.Texture?
  mut depth_view : @wgpu.TextureView?
  mut depth_width : UInt32
  mut depth_height : UInt32
  mut hello_shader : @wgpu.ShaderModule?
  mut hello_pipeline : @wgpu.RenderPipeline?
  mut hello_layout : @wgpu.BindGroupLayout?
  mut hello_group : @wgpu.BindGroup?
  mut hello_uniform : @wgpu.Buffer?
  mut hello_vertices : @wgpu.Buffer?
  mut hello_indices : @wgpu.Buffer?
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
      cube_shader: None,
      cube_pipeline: None,
      cube_layout: None,
      cube_group: None,
      cube_uniform: None,
      depth: None,
      depth_view: None,
      depth_width: 0U,
      depth_height: 0U,
      hello_shader: None,
      hello_pipeline: None,
      hello_layout: None,
      hello_group: None,
      hello_uniform: None,
      hello_vertices: None,
      hello_indices: None,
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
// Clears the window and draws nothing. `present_clear` still draws the triangle.
// Returns false when the view has no positive size yet.
pub fn SurfaceSession::present_color(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
) -> Bool raise NativeError {
  self.draw_color(width, height, color) catch {
    err => raise explain("\{err}")
  }
}

///|
fn SurfaceSession::draw_color(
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
// Returns false when the view has no positive size yet.
// Depth is Depth24Plus, cleared to 1. The MVP Y row is flipped on upload.
pub fn SurfaceSession::present_cube(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
) -> Bool raise NativeError {
  self.draw_cube(width, height, color) catch {
    err => raise explain("\{err}")
  }
}

///|
fn SurfaceSession::draw_cube(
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
  let depth_view = self.ensure_depth(self.width, self.height)
  self.ensure_cube()
  self.write_cube_mvp()
  let frame = self.surface.get_current_texture_or_raise()
  let texture = frame.take_texture()
  frame.release()
  let view = texture.create_view()
  let encoder = self.device.create_command_encoder()
  let pass = encoder.begin_render_pass_color_depth_u32(
    view,
    depth_view,
    color_clear_r_f32=color.r,
    color_clear_g_f32=color.g,
    color_clear_b_f32=color.b,
    color_clear_a_f32=color.a,
    depth_clear_value_f32=1.0,
  )
  match (self.cube_pipeline, self.cube_group) {
    (Some(pipeline), Some(group)) => {
      pass.set_pipeline(pipeline)
      pass.set_bind_group0(group)
      pass.draw(36U, 1U, 0U, 0U)
    }
    _ => ()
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
fn SurfaceSession::ensure_depth(
  self : SurfaceSession,
  width : UInt32,
  height : UInt32,
) -> @wgpu.TextureView {
  match self.depth_view {
    Some(view) =>
      if self.depth_width == width && self.depth_height == height {
        return view
      }
    None => ()
  }
  match self.depth_view {
    Some(view) => view.release()
    None => ()
  }
  match self.depth {
    Some(texture) => texture.release()
    None => ()
  }
  let texture = self.device.create_texture_depth24plus_2d(width, height)
  let view = texture.create_view()
  self.depth = Some(texture)
  self.depth_view = Some(view)
  self.depth_width = width
  self.depth_height = height
  view
}

///|
fn SurfaceSession::ensure_cube(self : SurfaceSession) -> Unit raise NativeError {
  match (self.format, self.cube_pipeline) {
    (None, _) => raise explain("surface format is missing")
    (Some(_), Some(_)) => ()
    (Some(format), None) => {
      let shader = self.device.create_shader_module_wgsl(cube_shader())
      let pipeline = self.device.create_render_pipeline_color_format_entries(
        shader,
        format,
        depth=true,
      )
      let layout = pipeline.get_bind_group_layout(0U)
      let usage = @wgpu.BufferUsage::from_u64(
        @wgpu.BUFFER_USAGE_UNIFORM | @wgpu.BUFFER_USAGE_COPY_DST,
      )
      let uniform = self.device.create_buffer(size=64UL, usage~)
      let group = self.device.create_bind_group_uniform_buffer(layout, uniform)
      self.cube_shader = Some(shader)
      self.cube_pipeline = Some(pipeline)
      self.cube_layout = Some(layout)
      self.cube_uniform = Some(uniform)
      self.cube_group = Some(group)
    }
  }
}

///|
fn aspect_of(width : UInt32, height : UInt32) -> Float {
  let w = Float::from_double(width.to_double())
  let h = Float::from_double(height.to_double())
  w / h
}

///|
fn SurfaceSession::write_cube_mvp(
  self : SurfaceSession,
) -> Unit raise NativeError {
  match self.cube_uniform {
    None => raise explain("cube uniform is missing")
    Some(buffer) => {
      let mvp = flip_clip_y(cube_mvp(aspect_of(self.width, self.height)))
      self.queue.write_buffer(buffer, 0UL, mat4_column_major_bytes(mvp))
    }
  }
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
  self.release_hello()
  match self.cube_group {
    Some(group) => group.release()
    None => ()
  }
  match self.cube_layout {
    Some(layout) => layout.release()
    None => ()
  }
  match self.cube_uniform {
    Some(buffer) => buffer.release()
    None => ()
  }
  match self.cube_pipeline {
    Some(pipeline) => pipeline.release()
    None => ()
  }
  match self.cube_shader {
    Some(shader) => shader.release()
    None => ()
  }
  match self.depth_view {
    Some(view) => view.release()
    None => ()
  }
  match self.depth {
    Some(texture) => texture.release()
    None => ()
  }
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
