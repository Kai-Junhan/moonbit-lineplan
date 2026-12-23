///|
/// Exhaustively enumerate boundaries and integer sites without prefix sums or medians.
fn brute(
  x : Array[Int32],
  w : Array[Int32],
  a : Int32,
  k : Int32,
  cap : Int32,
  r : Int32,
) -> Int64 {
  if k == 0 {
    return if a == x.length() { 0L } else { -1L }
  }
  let mut best = -1L
  for end = a; end <= x.length() - k; end = end + 1 {
    let tail = brute(x, w, end + 1, k - 1, cap, r)
    if tail < 0L {
      continue
    }
    for s = x[a]; s <= x[end]; s = s + 1 {
      let mut cost = tail
      let mut load = 0
      let mut ok = true
      for i = a; i <= end; i = i + 1 {
        load += w[i]
        let d = (x[i] - s).abs()
        if d > r || load > cap {
          ok = false
          break
        }
        cost += (w[i] * d).to_int64()
      }
      if ok && (best < 0L || cost < best) {
        best = cost
      }
    }
  }
  best
}

///|
test "all 3136 combinations of seven weight patterns, four station counts, and capacity/radius limits" {
  let x = [0, 2, 5, 9]
  for mask = 0; mask < 7; mask = mask + 1 {
    let w = Array::makei(4, i => 1 + ((mask >> i) & 1))
    for k = 1; k <= 4; k = k + 1 {
      for cap = 1; cap <= 8; cap = cap + 1 {
        for r = 0; r < 14; r = r + 1 {
          let expected = brute(x, w, 0, k, cap, r)
          match solve(x, w, k, cap, r) {
            None => assert_true(expected == -1L)
            Some(p) => {
              assert_true(p.total == expected && p.zones.length() == k)
              let mut next = 0
              let mut total = 0L
              for z in p.zones {
                assert_true(z.first == next && z.last >= next && z.last < 4)
                let mut load = 0
                let mut cost = 0L
                for i = z.first; i <= z.last; i = i + 1 {
                  let d = (x[i] - z.station).abs()
                  assert_true(d <= r)
                  load += w[i]
                  cost += (d * w[i]).to_int64()
                }
                assert_true(load <= cap && load == z.load && cost == z.cost)
                total += cost
                next = z.last + 1
              }
              assert_true(next == 4 && total == expected)
            }
          }
        }
      }
    }
  }
}

///|
test "wide integer cost and exact radius" {
  let plan = solve([0, 1000000], [500000000, 500000000], 1, 1000000000, 500000).unwrap()
  assert_true(plan.total == 500000000000000L && plan.zones[0].station == 500000)
}

///|
test "invalid inputs are distinct from infeasibility" {
  for x in [[], [3, 3], [2, 1], [-1, 0], [0, 1000001]] {
    assert_true(rejected(x, [1, 1], 1, 10, 10))
  }
  assert_true(rejected([1, 2], [1000000000, 1], 1, 1, 1))
  assert_true(rejected([1], [0], 1, 1, 1))
  assert_true(rejected([1], [1], 1, 1, -1))
  assert_true(solve([0, 2, 4], [3, 3, 3], 2, 5, 4) is None)
}

///|
test "ties and singleton zones" {
  let p = solve([1, 3, 5], [1, 1, 1], 2, 9, 9).unwrap()
  assert_true(p.zones[0].last == 0 && p.zones[1].station == 3)
  assert_true(solve([0, 4, 7], [1, 2, 3], 3, 3, 0).unwrap().total == 0L)
}

///|
fn rejected(
  x : Array[Int32],
  w : Array[Int32],
  k : Int32,
  c : Int32,
  r : Int32,
) -> Bool {
  try solve(x, w, k, c, r) catch {
    _ => true
  } noraise {
    _ => false
  }
}

///|
test "single station covers the full range or rejects the request" {
  let x = Array::makei(2000, i => i)
  let w = Array::make(2000, 1)
  let p = solve(x, w, 1, 2000, 2000).unwrap()
  assert_true(p.total == 1000000L && p.zones[0].station == 999)
  assert_true(solve(x, w, 1, 1999, 2000) is None)
  assert_true(solve(x, w, 1, 2000, 999) is None)
}

///|
test "station and input limits" {
  assert_true(
    rejected(Array::makei(2001, i => i), Array::make(2001, 1), 1, 1, 0),
  )
  assert_true(
    rejected(Array::makei(101, i => i), Array::make(101, 1), 101, 1, 0),
  )
  assert_true(rejected([0], [1], 0, 1, 0))
  assert_true(rejected([0], [1], 2, 1, 0))
  assert_true(rejected([0], [1], 1, 0, 0))
  assert_true(rejected([0], [], 1, 1, 0))
}

///|
test "thresholds validate the whole input before returning infeasible" {
  let bad_order = try min_stations([2, 1], [5, 1], 1, 1) catch {
    InvalidInput(_) => true
  } noraise {
    _ => false
  }
  let overflow = try min_radius([0, 1], [1000000000, 1], 1, 1) catch {
    InvalidInput(_) => true
  } noraise {
    _ => false
  }
  assert_true(bad_order && overflow)
}
