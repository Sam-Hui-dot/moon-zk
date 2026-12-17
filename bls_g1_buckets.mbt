///|
// Pair affine points in each signed bucket. One Montgomery inversion
// serves many independent sums. Reuse the queue across all windows.
priv struct BlsAffineBuckets {
  pending : FixedArray[BlsG1]
  index : FixedArray[Int32]
  left : FixedArray[BlsG1]
  right : FixedArray[BlsG1]
  prefix : FixedArray[BlsFp]
  delta : FixedArray[BlsFp]
  mut size : Int32
}

///|
fn BlsAffineBuckets::new(count : Int32) -> BlsAffineBuckets {
  let cap = 2048
  let id = BlsG1::identity()
  {
    pending: FixedArray::make(count, id),
    index: FixedArray::make(cap, 0),
    left: FixedArray::make(cap, id),
    right: FixedArray::make(cap, id),
    prefix: FixedArray::make(cap, BlsFp::zero()),
    delta: FixedArray::make(cap, BlsFp::zero()),
    size: 0,
  }
}

///|
fn BlsAffineBuckets::push(
  self : BlsAffineBuckets,
  b : Int32,
  p : BlsG1,
  buckets : FixedArray[BlsG1Projective],
) -> Unit {
  let a = self.pending[b]
  if a.infinity {
    self.pending[b] = p
    return
  }
  self.pending[b] = BlsG1::identity()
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
fn BlsAffineBuckets::reduce(
  self : BlsAffineBuckets,
  buckets : FixedArray[BlsG1Projective],
) -> Unit {
  let n = self.size
  let mut product = BlsFp::one()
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
fn BlsAffineBuckets::finish(
  self : BlsAffineBuckets,
  buckets : FixedArray[BlsG1Projective],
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
      self.pending[b] = BlsG1::identity()
    }
  }
}
