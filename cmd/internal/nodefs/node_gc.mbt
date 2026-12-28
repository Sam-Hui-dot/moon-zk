///|
// Wasm GC arrays have no linear memory. Transfer bytes via a single
// synchronous scratch buffer owned by the invoking Node process.
fn begin(size : Int32) -> Unit = "cli" "begin"

///|
fn put(i : Int32, byte : Int32) -> Unit = "cli" "put"

///|
fn get(i : Int32) -> Int32 = "cli" "get"

///|
fn select_path() -> Unit = "cli" "selectPath"

///|
fn read_size() -> Int32 = "cli" "read"

///|
fn save(exclusive : Bool, mode : Int32) -> Unit = "cli" "save"

///|
fn mkdir_host(recursive : Bool) -> Unit = "cli" "mkdir"

///|
fn random_fill(size : Int32) -> Int32 = "cli" "randomFill"

///|
fn arg_count() -> Int32 = "cli" "argCount"

///|
fn argument(i : Int32) -> Int32 = "cli" "argument"

///|
fn receive(n : Int32) -> Bytes {
  Bytes::makei(n, i => get(i).to_byte())
}

///|
fn send(data : Bytes) -> Unit {
  begin(data.length())
  for i in 0..<data.length() {
    put(i, data[i].to_int())
  }
}

///|
fn set_path(path : String) -> Unit {
  send(@utf8.encode(path))
  select_path()
}

///|
fn read(path : String) -> Bytes {
  set_path(path)
  receive(read_size())
}

///|
fn write(path : String, data : Bytes, exclusive : Bool, mode : Int32) -> Unit {
  set_path(path)
  send(data)
  save(exclusive, mode)
}

///|
fn make_dir(path : String, recursive : Bool) -> Unit {
  set_path(path)
  mkdir_host(recursive)
}

///|
pub fn args() -> Array[String] {
  Array::makei(arg_count(), i => try! @utf8.decode(receive(argument(i))[:]))
}

///|
pub fn random_bytes(n : Int32) -> Bytes? {
  if random_fill(n) == n {
    Some(receive(n))
  } else {
    None
  }
}
