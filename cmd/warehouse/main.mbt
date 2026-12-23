///|
fn main {
  // Aisle positions in metres and deliveries per hour, one batch per bay.
  let x = [0, 4, 9, 20, 24, 30]
  let w = [2, 4, 2, 3, 1, 4]
  let cap = 8
  let k = (try! @lineplan.min_stations(x, w, cap, 6)).unwrap()
  let r = (try! @lineplan.min_radius(x, w, k, cap)).unwrap()
  let plan = (try! @lineplan.solve(x, w, k, cap, r)).unwrap()
  println("stations=\{k} radius=\{r}")
  println(@json.ToJson::to_json(plan).stringify())
}
