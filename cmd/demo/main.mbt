///|
fn main {
  for
    result in [
      try! @lineplan.solve([0, 4, 20, 24], [3, 1, 1, 3], 2, 4, 4),
      try! @lineplan.solve([0, 10], [9, 1], 1, 10, 6),
      try! @lineplan.solve([0, 2, 4], [3, 3, 3], 2, 5, 4),
    ] {
    match result {
      Some(plan) => println(plan.to_json().stringify())
      None => println("infeasible")
    }
  }
}
