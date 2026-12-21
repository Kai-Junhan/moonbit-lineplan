///|
/// A feasible prefix stays feasible when shortened on either side.
/// Taking the longest prefix leaves the smallest remaining suffix.
fn greedy_count(
  x : Array[Int32],
  w : Array[Int32],
  cap : Int32,
  radius : Int32,
) -> Int32? {
  let mut count = 1
  let mut first = x[0]
  let mut load = 0
  for i, weight in w {
    if weight > cap {
      return None
    }
    if load + weight > cap || (x[i] - first + 1) / 2 > radius {
      count += 1
      first = x[i]
      load = 0
    }
    load += weight
  }
  Some(count)
}

///|
/// Minimum number of nonempty zones. None if any single load exceeds capacity.
pub fn min_stations(
  x : Array[Int32],
  weights : Array[Int32],
  capacity : Int32,
  radius : Int32,
) -> Int32? raise PlanError {
  ignore(prepare(x, weights, 1, capacity, radius))
  greedy_count(x, weights, capacity, radius)
}

///|
/// Smallest integer radius for k zones. None if no radius fits the loads.
pub fn min_radius(
  x : Array[Int32],
  weights : Array[Int32],
  k : Int32,
  capacity : Int32,
) -> Int32? raise PlanError {
  ignore(prepare(x, weights, k, capacity, 0))
  let mut hi = (x[x.length() - 1] - x[0] + 1) / 2
  if greedy_count(x, weights, capacity, hi).unwrap_or(k + 1) > k {
    return None
  }
  let mut lo = 0
  while lo < hi {
    let mid = (hi + lo) / 2
    if greedy_count(x, weights, capacity, mid).unwrap_or(k + 1) <= k {
      hi = mid
    } else {
      lo = mid + 1
    }
  }
  Some(lo)
}
