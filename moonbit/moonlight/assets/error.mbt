///|
pub suberror AssetError {
  AssetError(String)
}

///|
pub fn AssetError::message(self : AssetError) -> String {
  let AssetError(text) = self
  text
}

///|
fn explain(text : String) -> AssetError {
  AssetError("glb: \{text}")
}
