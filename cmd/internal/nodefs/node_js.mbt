///|
extern "js" fn read(path : String) -> Bytes =
  #| path => new Uint8Array(process.getBuiltinModule("node:fs").readFileSync(path))

///|
extern "js" fn write(
  path : String,
  data : Bytes,
  exclusive : Bool,
  mode : Int32,
) -> Unit =
  #| (path, data, exclusive, mode) => process.getBuiltinModule("node:fs").writeFileSync(path, data, { flag: exclusive ? "wx" : "w", mode })

///|
extern "js" fn make_dir(path : String, recursive : Bool) -> Unit =
  #| (path, recursive) => { process.getBuiltinModule("node:fs").mkdirSync(path, { recursive: !!recursive }); }
