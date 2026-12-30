///|
test "uneven spacing and loads versus all cuts and sites" {
  for mask = 0; mask < 32; mask = mask + 1 {
    let x = [0, 1, 4, 6, 9]
    let w = Array::makei(5, i => 1 + 2 * ((mask >> i) & 1))
    for cap in [2, 3, 4, 6, 9, 15] {
      for r in [0, 1, 2, 3, 5] {
        for k = 1; k <= 5; k = k + 1 {
          let expected = brute(x, w, 0, k, cap, r)
          match solve(x, w, k, cap, r) {
            None => assert_true(expected == -1L)
            Some(p) => assert_true(p.total == expected && p.zones.length() == k)
          }
        }
      }
    }
  }
}

///|
test "full capacity, one fewer station, and slack" {
  let x = Array::makei(2000, i => i)
  let w = Array::make(2000, 1)
  assert_true(solve(x, w, 99, 20, 10) is None)
  assert_true(solve(x, w, 100, 22, 11).unwrap().total == 10000L)
}
