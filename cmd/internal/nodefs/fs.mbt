///|
// The Node host performs synchronous file operations. Preserve exclusive
// creation and pass the caller's permission bits through to open(2).
pub(all) enum CreateMode {
  CreateNew
  CreateOrTruncate
}

///|
pub trait Content {
  fn binary(Self) -> Bytes
}

///|
pub impl Content for String with fn binary(self) {
  @utf8.encode(self)
}

///|
pub impl Content for Bytes with fn binary(self) {
  self
}

///|
pub enum Input {
  Input(Bytes)
}

///|
pub fn Input::binary(self : Input) -> Bytes {
  let Input(data) = self
  data
}

///|
pub fn Input::text(self : Input) -> String raise {
  @utf8.decode(self.binary()[:])
}

///|
#warnings("-unused_async")
pub async fn read_file(path : String) -> Input {
  Input(read(path))
}

///|
#warnings("-unused_async")
pub async fn mkdir(path : String, recursive~ : Bool) -> Unit {
  make_dir(path, recursive)
}

///|
#warnings("-unused_async")
pub async fn[T : Content] write_file(
  path : String,
  data : T,
  create_mode~ : CreateMode,
  permission~ : Int32 = 0o666,
) -> Unit {
  write(path, data.binary(), create_mode is CreateNew, permission)
}
