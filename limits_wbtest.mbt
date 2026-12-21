///|
test "minimum radius and count versus all feasible partitions at every radius" {
  for x in [[0], [0, 1], [0, 5, 7], [2, 3, 6, 7, 9]] {
    for mask = 0; mask < 1 << x.length(); mask = mask + 1 {
      let w = Array::makei(x.length(), i => 1 + ((mask >> i) & 1))
      for cap = 1; cap <= 10; cap = cap + 1 {
        let minima : Array[Int32?] = Array::make(x.length(), None)
        for r = 0; r <= 5; r = r + 1 {
          let mut count = None
          for k = 1; k <= x.length(); k = k + 1 {
            if brute(x, w, 0, k, cap, r) >= 0L {
              if count is None {
                count = Some(k)
              }
              if minima[k - 1] is None {
                minima[k - 1] = Some(r)
              }
            }
          }
          assert_true(min_stations(x, w, cap, r) == count)
        }
        for i, expected in minima {
          assert_true(min_radius(x, w, i + 1, cap) == expected)
        }
      }
    }
  }
}

///|
test "capacity may force more than 100 stations in the counting API" {
  let x = Array::makei(2000, i => i)
  let w = Array::make(2000, 1)
  assert_true(min_stations(x, w, 1, 2147483647) == Some(2000))
  assert_true(min_radius(x, w, 100, 20) == Some(10))
  assert_true(solve(x, w, 100, 20, 10).unwrap().total == 10000L)
}
