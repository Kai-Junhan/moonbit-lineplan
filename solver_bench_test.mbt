///|
test "bench 2000 points, unit loads" (b : @bench.T) {
  let x = Array::makei(2000, i => i)
  let w = Array::make(2000, 1)
  b.bench(name="min_stations", () => {
    b.keep(try! @lineplan.min_stations(x, w, 20, 10))
  })
  b.bench(name="min_radius", () => {
    b.keep(try! @lineplan.min_radius(x, w, 100, 20))
  })
  b.bench(name="solve tight k=100", () => {
    b.keep(try! @lineplan.solve(x, w, 100, 20, 10))
  })
  b.bench(name="solve loose k=1", () => {
    b.keep(try! @lineplan.solve(x, w, 1, 2000, 2000))
  })
}

///|
test "bench tight and impossible patrol routes" (b : @bench.T) {
  let x = Array::makei(2000, i => i)
  let w = Array::make(2000, 1)
  b.bench(name="solve short k=99", () => {
    b.keep(try! @lineplan.solve(x, w, 99, 20, 10))
  })
  b.bench(name="solve spare k=100", () => {
    b.keep(try! @lineplan.solve(x, w, 100, 22, 11))
  })
}
