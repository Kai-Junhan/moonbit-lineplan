///|
test "a radius just below the minimum cannot cover all points" {
  let x = [0, 3, 12, 19]
  let w = [1, 1, 1, 1]
  let r = @lineplan.min_radius(x, w, 2, 2).unwrap()
  assert_true(r == 4)
  assert_true(@lineplan.min_stations(x, w, 2, r - 1) == Some(3))
  assert_true(@lineplan.solve(x, w, 2, 2, r - 1) is None)
  assert_true(@lineplan.solve(x, w, 2, 2, r).unwrap().total == 10L)
}

///|
test "recover every assignment and recompute the weighted cost" {
  let x = [0, 4, 9, 20, 24, 30]
  let w = [2, 4, 2, 3, 1, 4]
  let p = @lineplan.solve(x, w, 2, 8, 5).unwrap()
  let mut next = 0
  let mut total = 0L
  for z in p.zones {
    assert_true(z.first == next && z.last >= next && z.last < x.length())
    let mut cost = 0L
    let mut load = 0
    for i = z.first; i <= z.last; i = i + 1 {
      let d = (z.station - x[i]).abs()
      assert_true(d <= 5)
      load += w[i]
      cost += d.to_int64() * w[i].to_int64()
    }
    assert_true(load == z.load && load <= 8 && cost == z.cost)
    total += cost
    next = z.last + 1
  }
  assert_true(next == x.length() && p.zones.length() == 2)
  assert_true(total == p.total && total == 54L)
}

///|
test "unsorted input raises while indivisible loads return None" {
  let rejected = try @lineplan.solve([2, 1], [1, 1], 1, 2, 1) catch {
    @lineplan.InvalidInput(_) => true
  } noraise {
    _ => false
  }
  assert_true(rejected)
  assert_true(@lineplan.min_radius([0, 2, 4], [3, 3, 3], 2, 5) is None)
}

///|
test "translation preserves costs and moves sites even near the upper bound" {
  let w = [2, 7, 1, 5]
  let x = [0, 3, 8, 11]
  let offset = 999989
  let shifted = x.map(v => v + offset)
  for k = 1; k <= 4; k = k + 1 {
    let a = @lineplan.solve(x, w, k, 15, 6).unwrap()
    let b = @lineplan.solve(shifted, w, k, 15, 6).unwrap()
    assert_true(a.total == b.total)
    for i, z in a.zones {
      let other = b.zones[i]
      assert_true(z.station + offset == other.station)
      assert_true(z.first == other.first && z.last == other.last)
    }
  }
}
