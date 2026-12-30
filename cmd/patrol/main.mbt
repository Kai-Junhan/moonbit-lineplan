///|
fn main {
  let x = [0, 3, 12, 19]
  let visits = [1, 1, 1, 1]
  let cap = 2
  let teams = 2
  match (try! @lineplan.solve(x, visits, teams, cap, 3)) {
    None => println("two teams at 3 km: infeasible")
    Some(_) => println("two teams at 3 km: feasible")
  }
  if (try! @lineplan.min_stations(x, visits, cap, 3)) is Some(count) {
    println("teams at 3 km: \{count}")
  }
  if (try! @lineplan.min_radius(x, visits, teams, cap)) is Some(r) {
    println("radius for two teams: \{r} km")
    if (try! @lineplan.solve(x, visits, teams, cap, r)) is Some(plan) {
      println(@json.ToJson::to_json(plan).stringify())
    }
  }
}
