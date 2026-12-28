///|
// Lambert from the scene light. Intensity 5 is full brightness.
// Roughness and metallic stay on the material; this is not Cook-Torrance.
pub fn hello_shader() -> String {
  let source =
    #|struct VSOut {
    #|  @builtin(position) pos : vec4<f32>,
    #|  @location(0) color : vec4<f32>,
    #|  @location(1) normal : vec3<f32>,
    #|}
    #|
    #|struct Frame {
    #|  mvp : mat4x4<f32>,
    #|  model : mat4x4<f32>,
    #|  light_dir : vec3<f32>,
    #|  light : vec4<f32>,
    #|}
    #|
    #|@group(0) @binding(0)
    #|var<uniform> frame : Frame;
    #|
    #|@vertex
    #|fn vs_main(
    #|  @location(0) position : vec3<f32>,
    #|  @location(1) normal : vec3<f32>,
    #|  @location(2) color : vec4<f32>,
    #|) -> VSOut {
    #|  var out : VSOut;
    #|  out.pos = frame.mvp * vec4<f32>(position, 1.0);
    #|  out.color = color;
    #|  out.normal = (frame.model * vec4<f32>(normal, 0.0)).xyz;
    #|  return out;
    #|}
    #|
    #|@fragment
    #|fn fs_main(in : VSOut) -> @location(0) vec4<f32> {
    #|  let raw = -frame.light_dir;
    #|  let to_light = raw / max(length(raw), 0.0001);
    #|  let n = normalize(in.normal);
    #|  let lit = max(dot(n, to_light), 0.0);
    #|  let gain = lit * frame.light.a / 5.0;
    #|  let shade = in.color.rgb * (vec3<f32>(0.18) + frame.light.rgb * (0.82 * gain));
    #|  return vec4<f32>(shade, in.color.a);
    #|}
  source
}

///|
fn append_bytes(out : Array[Byte], bytes : Bytes) -> Unit {
  for i in 0..<bytes.length() {
    out.push(bytes[i])
  }
}

///|
fn append_f32(out : Array[Byte], value : Float) -> Unit {
  let piece = f32_le_bytes(value)
  for i in 0..<piece.length() {
    out.push(piece[i])
  }
}

///|
// 160 bytes: mvp, model, light direction plus pad, light color and intensity.
pub fn hello_frame_bytes(
  mvp : @math.Mat4,
  model : @math.Mat4,
  light_direction : @math.Vec3,
  light_color : @math.Vec3,
  light_intensity : Float,
) -> Bytes {
  let out : Array[Byte] = []
  append_bytes(out, mat4_column_major_bytes(mvp))
  append_bytes(out, mat4_column_major_bytes(model))
  append_f32(out, light_direction.x)
  append_f32(out, light_direction.y)
  append_f32(out, light_direction.z)
  let pad : Float = 0.0
  append_f32(out, pad)
  append_f32(out, light_color.x)
  append_f32(out, light_color.y)
  append_f32(out, light_color.z)
  append_f32(out, light_intensity)
  Bytes::from_array(out)
}

///|
fn build_hello_pipeline(
  device : @wgpu.Device,
  shader : @wgpu.ShaderModule,
  format : @wgpu.TextureFormat,
) -> @wgpu.RenderPipeline raise NativeError {
  try {
    let builder = @wgpu.RenderPipelineDescBuilder::new(shader)
    builder.set_color_target_format(format)
    builder.set_topology_u32(@wgpu.PRIMITIVE_TOPOLOGY_TRIANGLE_LIST)
    builder.set_cull_mode_u32(@wgpu.CULL_MODE_NONE)
    builder.set_depth_stencil(
      @wgpu.TextureFormat::from_u32(@wgpu.TEXTURE_FORMAT_DEPTH24_PLUS),
    )
    builder.set_vertex_buffer_layout(40UL, @wgpu.VERTEX_STEP_MODE_VERTEX)
    builder.add_vertex_attribute(@wgpu.VERTEX_FORMAT_FLOAT32X3, 0UL, 0U)
    builder.add_vertex_attribute(@wgpu.VERTEX_FORMAT_FLOAT32X3, 12UL, 1U)
    builder.add_vertex_attribute(@wgpu.VERTEX_FORMAT_FLOAT32X4, 24UL, 2U)
    builder.create_pipeline(device)
  } catch {
    err => raise explain(err.message())
  }
}

///|
fn SurfaceSession::ensure_hello(
  self : SurfaceSession,
  vertices : Bytes,
  indices : Bytes,
) -> Unit raise NativeError {
  match (self.format, self.hello_pipeline) {
    (None, _) => raise explain("surface format is missing")
    (Some(_), Some(_)) => ()
    (Some(format), None) => {
      let shader = self.device.create_shader_module_wgsl(hello_shader())
      let pipeline = build_hello_pipeline(self.device, shader, format)
      let layout = pipeline.get_bind_group_layout(0U)
      let usage = @wgpu.BufferUsage::from_u64(
        @wgpu.BUFFER_USAGE_UNIFORM | @wgpu.BUFFER_USAGE_COPY_DST,
      )
      let uniform = self.device.create_buffer(size=160UL, usage~)
      let group = self.device.create_bind_group_uniform_buffer(layout, uniform)
      let vertex_usage = @wgpu.BufferUsage::from_u64(@wgpu.BUFFER_USAGE_VERTEX)
      let index_usage = @wgpu.BufferUsage::from_u64(@wgpu.BUFFER_USAGE_INDEX)
      self.hello_shader = Some(shader)
      self.hello_pipeline = Some(pipeline)
      self.hello_layout = Some(layout)
      self.hello_uniform = Some(uniform)
      self.hello_group = Some(group)
      self.hello_vertices = Some(
        self.device.create_buffer_init(usage=vertex_usage, vertices),
      )
      self.hello_indices = Some(
        self.device.create_buffer_init(usage=index_usage, indices),
      )
    }
  }
}

///|
fn as_count(value : Int32) -> UInt32 {
  if value <= 0 {
    0U
  } else {
    value.reinterpret_as_uint()
  }
}

///|
// Draws one mesh from CPU bytes. The MVP Y row is flipped on upload.
// Returns false when the view has no positive size yet.
pub fn SurfaceSession::present_hello(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
  view_proj : @math.Mat4,
  model : @math.Mat4,
  light_direction : @math.Vec3,
  light_color : @math.Vec3,
  light_intensity : Float,
  vertices : Bytes,
  indices : Bytes,
  index_count : Int32,
) -> Bool raise NativeError {
  self.draw_hello(
    width, height, color, view_proj, model, light_direction, light_color, light_intensity,
    vertices, indices, index_count,
  ) catch {
    err => raise explain("\{err}")
  }
}

///|
fn SurfaceSession::draw_hello(
  self : SurfaceSession,
  width : Int32,
  height : Int32,
  color : ClearColor,
  view_proj : @math.Mat4,
  model : @math.Mat4,
  light_direction : @math.Vec3,
  light_color : @math.Vec3,
  light_intensity : Float,
  vertices : Bytes,
  indices : Bytes,
  index_count : Int32,
) -> Bool raise {
  self.surface.sync_macos_ns_view_layer_u64(self.ns_view)
  let ready = self.ensure(width, height)
  if !ready {
    return false
  }
  let depth_view = self.ensure_depth(self.width, self.height)
  self.ensure_hello(vertices, indices)
  match self.hello_uniform {
    None => raise explain("hello uniform is missing")
    Some(buffer) => {
      let mvp = flip_clip_y(view_proj.mul(model))
      let bytes = hello_frame_bytes(
        mvp, model, light_direction, light_color, light_intensity,
      )
      self.queue.write_buffer(buffer, 0UL, bytes)
    }
  }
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
  match
    (
      self.hello_pipeline,
      self.hello_group,
      self.hello_vertices,
      self.hello_indices,
    ) {
    (Some(pipeline), Some(group), Some(vertex_buffer), Some(index_buffer)) => {
      pass.set_pipeline(pipeline)
      pass.set_bind_group0(group)
      pass.set_vertex_buffer(0U, vertex_buffer, 0UL, vertex_buffer.size())
      pass.set_index_buffer_u32(index_buffer, 0UL, index_buffer.size())
      pass.draw_indexed(as_count(index_count), 1U, 0U, 0, 0U)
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
pub fn SurfaceSession::release_hello(self : SurfaceSession) -> Unit {
  match self.hello_group {
    Some(group) => group.release()
    None => ()
  }
  match self.hello_layout {
    Some(layout) => layout.release()
    None => ()
  }
  match self.hello_uniform {
    Some(buffer) => buffer.release()
    None => ()
  }
  match self.hello_vertices {
    Some(buffer) => buffer.release()
    None => ()
  }
  match self.hello_indices {
    Some(buffer) => buffer.release()
    None => ()
  }
  match self.hello_pipeline {
    Some(pipeline) => pipeline.release()
    None => ()
  }
  match self.hello_shader {
    Some(shader) => shader.release()
    None => ()
  }
}
