///|
// Write k = a + d*b, d = |x|². For 0 <= k < r = d²-d+1 both
// magnitudes fit in 128 bits. On G1[r], phi(P) = [-d]P, so the
// signed GLV coefficients are (a, -b). No such identity on the cofactor.
let bls_glv_d : U256 = U256::new(0x100000000UL, 0xac45a4010001a402UL, 0UL, 0UL)

///|
fn bls_glv_split(k : U256) -> (U256, U256) {
  // floor(2^256 / d). Truncation underestimates k/d by less than one.
  let reciprocal = U256::new(
    0x63f6e522f6cfee2eUL, 0x7c6becf1e01faaddUL, 1UL, 0UL,
  )
  let t = wide_product(k, reciprocal)
  let q = U256::new(t.l4, t.l5, 0UL, 0UL)
  let p = wide_product(q, bls_glv_d)
  let rem = k.sub_borrow(U256::new(p.l0, p.l1, p.l2, p.l3)).1
  if rem.cmp(bls_glv_d) >= 0 {
    (rem.sub_borrow(bls_glv_d).1, q.add_carry(U256::one()).0)
  } else {
    (rem, q)
  }
}

///|
// One more split in radix |x| for G2. Input is strictly below |x|².
fn bls_split_seed(k : U256) -> (UInt64, UInt64) {
  // floor(2^128 / |x|), with the same one-step correction.
  let t = wide_product(k, U256::new(0x381204ca56cd56b5UL, 1UL, 0UL, 0UL))
  let q = t.l2
  let p = mul_u64_wide(q, bls_seed_abs)
  let rem = k.sub_borrow(U256::new(p.lo, p.hi, 0UL, 0UL)).1
  if rem.l1 != 0UL || rem.l0 >= bls_seed_abs {
    (rem.l0 - bls_seed_abs, q + 1UL)
  } else {
    (rem.l0, q)
  }
}

///|
// Width-5 non-adjacent form. The spare top position absorbs the
// last carry. Recode the scalar without shifting a U256 at each bit.
fn glv_wnaf(k : U256, bits : Int32) -> FixedArray[Int32] {
  let digits = FixedArray::make(bits + 1, 0)
  let mut carry = 0
  let mut i = 0
  while i < bits {
    let w = k.window(i, 5) + carry
    if (w & 1) == 0 {
      i += 1
    } else {
      carry = w >> 4
      digits[i] = w - (carry << 5)
      i += 5
    }
  }
  if i == bits {
    digits[bits] = carry
  }
  digits
}
