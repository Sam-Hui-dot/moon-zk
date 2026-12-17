///|
// Pair affine points in each signed bucket. One Montgomery inversion
// serves many independent sums. Reuse the queue across all windows.
priv struct AffineBuckets {
  pending : FixedArray[G1Affine]
  index : FixedArray[Int32]
  left : FixedArray[G1Affine]
  right : FixedArray[G1Affine]
  prefix : FixedArray[Fp]
  delta : FixedArray[Fp]
  mut size : Int32
}

///|
fn AffineBuckets::new(count : Int32) -> AffineBuckets {
  let cap = 2048
  let id = G1Affine::identity()
  {
    pending: FixedArray::make(count, id),
    index: FixedArray::make(cap, 0),
    left: FixedArray::make(cap, id),
    right: FixedArray::make(cap, id),
    prefix: FixedArray::make(cap, Fp::zero()),
    delta: FixedArray::make(cap, Fp::zero()),
    size: 0,
  }
}

///|
fn AffineBuckets::push(
  self : AffineBuckets,
  b : Int32,
  p : G1Affine,
  buckets : FixedArray[G1Projective],
) -> Unit {
  let a = self.pending[b]
  if a.infinity {
    self.pending[b] = p
    return
  }
  self.pending[b] = G1Affine::identity()
  if a.x == p.x {
    // Inverses cancel. Handle doubling without a zero denominator.
    if a.y == p.y {
      buckets[b] = buckets[b].add(a.to_projective().double())
    }
    return
  }
  let i = self.size
  self.index[i] = b
  self.left[i] = a
  self.right[i] = p
  self.size += 1
}

///|
fn AffineBuckets::reduce(
  self : AffineBuckets,
  buckets : FixedArray[G1Projective],
) -> Unit {
  let n = self.size
  let mut product = Fp::one()
  for i in 0..<n {
    let dx = self.right[i].x.sub(self.left[i].x)
    self.delta[i] = dx
    self.prefix[i] = product
    product = product.mul(dx)
  }
  let mut inv = product.inv().unwrap()
  for i = n - 1; i >= 0; i = i - 1 {
    let a = self.left[i]
    let b = self.right[i]
    let slope = b.y.sub(a.y).mul(inv.mul(self.prefix[i]))
    inv = inv.mul(self.delta[i])
    let x = slope.square().sub(a.x).sub(b.x)
    self.left[i] = { x, y: slope.mul(a.x.sub(x)).sub(a.y), infinity: false, }
  }
  // At most one new pair per result, so writes cannot overtake reads.
  self.size = 0
  for i in 0..<n {
    self.push(self.index[i], self.left[i], buckets)
  }
  // If every sum found a partner the queue is still full, but
  // the corresponding pending slots have been emptied.
  if self.size == n {
    let i = n - 1
    let b = self.index[i]
    buckets[b] = buckets[b].add_mixed(self.left[i]).add_mixed(self.right[i])
    self.size -= 1
  }
}

///|
fn AffineBuckets::finish(
  self : AffineBuckets,
  buckets : FixedArray[G1Projective],
  highest : Int32,
) -> Unit {
  while self.size >= 128 {
    self.reduce(buckets)
  }
  for i in 0..<self.size {
    let b = self.index[i]
    buckets[b] = buckets[b].add_mixed(self.left[i]).add_mixed(self.right[i])
  }
  self.size = 0
  for b in 0..<highest {
    let p = self.pending[b]
    if !p.infinity {
      buckets[b] = buckets[b].add_mixed(p)
      self.pending[b] = G1Affine::identity()
    }
  }
}
