///|
fn length(slot : Int32) -> Int32 = "fixture" "length"

///|
fn read(slot : Int32, index : Int32) -> Int32 = "fixture" "read"

///|
fn main raise {
  fn input(slot : Int32) -> Bytes {
    Bytes::makei(length(slot), i => read(slot, i).to_byte())
  }
  println(@metrics.measure(input(0), input(1), input(2)))
}
