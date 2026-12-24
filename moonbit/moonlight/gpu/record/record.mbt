///|
// corresponds to a test double for kool 0.19.0 RenderBackend
pub struct RecordBackend {
  commands : Array[@gpu.Command]
}

///|
pub fn RecordBackend::new() -> RecordBackend {
  { commands: [], }
}

///|
pub fn RecordBackend::submit(
  self : RecordBackend,
  command : @gpu.Command,
) -> Unit {
  self.commands.push(command)
}

///|
pub fn RecordBackend::command_count(self : RecordBackend) -> Int32 {
  self.commands.length()
}

///|
pub fn RecordBackend::command(
  self : RecordBackend,
  index : Int32,
) -> @gpu.Command {
  self.commands[index]
}

///|
pub impl @gpu.Backend for RecordBackend with fn name(_self) {
  "record"
}

///|
pub impl @gpu.Backend for RecordBackend with fn supports_compute(_self) {
  false
}

///|
pub impl @gpu.Backend for RecordBackend with fn coordinates(_self) {
  @gpu.DeviceCoordinates::webgpu()
}

///|
pub impl @gpu.Backend for RecordBackend
