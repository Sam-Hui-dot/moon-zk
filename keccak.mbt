///|
// Keccak-f[1600] round constants and lane rotations from FIPS 202.
let keccak_rc : FixedArray[UInt64] = [
  0x0000000000000001UL, 0x0000000000008082UL, 0x800000000000808aUL, 0x8000000080008000UL,
  0x000000000000808bUL, 0x0000000080000001UL, 0x8000000080008081UL, 0x8000000000008009UL,
  0x000000000000008aUL, 0x0000000000000088UL, 0x0000000080008009UL, 0x000000008000000aUL,
  0x000000008000808bUL, 0x800000000000008bUL, 0x8000000000008089UL, 0x8000000000008003UL,
  0x8000000000008002UL, 0x8000000000000080UL, 0x000000000000800aUL, 0x800000008000000aUL,
  0x8000000080008081UL, 0x8000000000008080UL, 0x0000000080000001UL, 0x8000000080008008UL,
]

///|
let keccak_rot : FixedArray[Int32] = [
  0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43, 25, 39, 41, 45, 15, 21, 8, 18,
  2, 61, 56, 14,
]

///|
fn keccak_rotate(w : UInt64, n : Int32) -> UInt64 {
  if n == 0 {
    w
  } else {
    (w << n) | (w >> (64 - n))
  }
}

///|
fn keccak_permute(a : FixedArray[UInt64]) -> Unit {
  let c = FixedArray::make(5, 0UL)
  let b = FixedArray::make(25, 0UL)
  for rc in keccak_rc {
    for x in 0..<5 {
      c[x] = a[x] ^ a[x + 5] ^ a[x + 10] ^ a[x + 15] ^ a[x + 20]
    }
    for x in 0..<5 {
      let d = c[(x + 4) % 5] ^ keccak_rotate(c[(x + 1) % 5], 1)
      for y in 0..<5 {
        let lane = x + 5 * y
        b[y + 5 * ((2 * x + 3 * y) % 5)] = keccak_rotate(
          a[lane] ^ d,
          keccak_rot[lane],
        )
      }
    }
    for y in 0..<5 {
      for x in 0..<5 {
        let row = 5 * y
        a[row + x] = b[row + x] ^
          ((b[row + (x + 1) % 5] ^ 0xffffffffffffffffUL) & b[row + (x + 2) % 5])
      }
    }
    a[0] = a[0] ^ rc
  }
}

///|
// Ethereum Keccak-256 uses suffix 0x01, distinct from SHA3-256.
fn keccak256(data : BytesView) -> Bytes {
  let state = FixedArray::make(25, 0UL)
  let rate = 136
  let mut offset = 0
  while data.length() - offset >= rate {
    for i in 0..<rate {
      state[i / 8] = state[i / 8] ^
        (data[offset + i].to_uint64() << (i % 8 * 8))
    }
    keccak_permute(state)
    offset += rate
  }
  let tail = data.length() - offset
  for i in 0..<tail {
    state[i / 8] = state[i / 8] ^ (data[offset + i].to_uint64() << (i % 8 * 8))
  }
  state[tail / 8] = state[tail / 8] ^ (1UL << (tail % 8 * 8))
  state[16] = state[16] ^ (1UL << 63)
  keccak_permute(state)
  let digest = FixedArray::makei(32, i => {
    (state[i / 8] >> (i % 8 * 8)).to_byte()
  })
  Bytes::from_array(digest)
}

///|
fn keccak_scalar(buf : Buffer) -> Fr {
  Fr::from_u256_mod(try! U256::from_be_bytes(keccak256(buf.to_bytes()[:])[:]))
}

///|
test "Ethereum Keccak-256 vectors" {
  assert_eq(
    U256::from_be_bytes(keccak256(b""[:])[:]),
    U256::from_hex(
      "c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470",
    ),
  )
  assert_eq(
    U256::from_be_bytes(keccak256(b"abc"[:])[:]),
    U256::from_hex(
      "4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45",
    ),
  )
}
