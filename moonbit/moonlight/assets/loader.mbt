///|
// corresponds to kool 0.19.0 Assets.defaultLoader.loadBlob
pub(open) trait Loader {
  fn read(Self, String) -> Bytes raise AssetError
}

///|
pub struct Memory {
  files : Map[String, Bytes]
}

///|
pub fn Memory::new() -> Memory {
  { files: Map([]), }
}

///|
pub fn Memory::insert(self : Memory, path : String, bytes : Bytes) -> Unit {
  self.files[path] = bytes
}

///|
pub impl Loader for Memory with fn read(self, path) {
  match self.files.get(path) {
    Some(bytes) => bytes
    None => raise explain("no bytes at \{path}")
  }
}

///|
pub impl Loader for Memory
