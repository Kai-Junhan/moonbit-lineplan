///|
/// A nonempty contiguous group, indexed from first through last inclusive.
#derive(Eq, Debug, ToJson)
pub struct Zone {
  first : Int32
  last : Int32
  station : Int32
  load : Int32
  cost : Int64
}

///|
#derive(Eq, Debug, ToJson)
pub struct Plan {
  total : Int64
  zones : Array[Zone]
}

///|
#derive(Debug)
pub suberror PlanError {
  InvalidInput(String)
}

///|
/// Minimize the sum of weight * distance with exactly k contiguous zones.
/// Coordinates are sorted, distinct and nonnegative. None means infeasible.
pub fn solve(
  x : Array[Int32],
  weights : Array[Int32],
  k : Int32,
  capacity : Int32,
  radius : Int32,
) -> Plan? raise PlanError {
  validate(x, weights, k, capacity, radius)
  let sums = [0]
  let moments = [0L]
  for i, weight in weights {
    sums.push(sums[i] + weight)
    moments.push(moments[i] + weight.to_int64() * x[i].to_int64())
  }
  let n = x.length()
  let r = if radius > 1000000 { 1000000 } else { radius }
  let best = Array::makei(k + 1, _ => Array::make(n + 1, -1L))
  let cut = Array::makei(k + 1, _ => Array::make(n + 1, -1))
  let site = Array::makei(k + 1, _ => Array::make(n + 1, 0))
  best[0][0] = 0L
  // Each edge [a,b) extends finalized prefix states. Both cursors move right.
  // With one station the only reachable prefix is the empty prefix.
  let starts = if k == 1 { 1 } else { n }
  for a = 0; a < starts; a = a + 1 {
    let mut m = a
    let mut split = a
    for b = a + 1; b <= n; b = b + 1 {
      let load = sums[b] - sums[a]
      if load > capacity || x[b - 1] - x[a] > 2 * r {
        break
      }
      while 2 * (sums[m + 1] - sums[a]) < load {
        m += 1
      }
      let low = x[b - 1] - r
      let high = x[a] + r
      let center = if x[m] < low {
        low
      } else if x[m] > high {
        high
      } else {
        x[m]
      }
      while split < b && x[split] <= center {
        split += 1
      }
      let left = center.to_int64() * (sums[split] - sums[a]).to_int64() -
        (moments[split] - moments[a])
      let right = moments[b] -
        moments[split] -
        center.to_int64() * (sums[b] - sums[split]).to_int64()
      let start = if k > n - b { k - (n - b) } else { 1 }
      for j = start; j <= k && j <= a + 1; j = j + 1 {
        let before = best[j - 1][a]
        if before < 0L {
          continue
        }
        let score = before + left + right
        if best[j][b] < 0L || score < best[j][b] {
          best[j][b] = score
          cut[j][b] = a
          site[j][b] = center
        }
      }
    }
  }
  if best[k][n] < 0L {
    return None
  }
  let zones = []
  let mut b = n
  for j = k; j > 0; j = j - 1 {
    let a = cut[j][b]
    zones.push(Zone::{
      first: a,
      last: b - 1,
      station: site[j][b],
      load: sums[b] - sums[a],
      cost: best[j][b] - best[j - 1][a],
    })
    b = a
  }
  zones.rev_in_place()
  Some({ total: best[k][n], zones, })
}

///|
fn validate(
  x : Array[Int32],
  weights : Array[Int32],
  k : Int32,
  capacity : Int32,
  radius : Int32,
) -> Unit raise PlanError {
  let n = x.length()
  if n < 1 ||
    n > 2000 ||
    weights.length() != n ||
    k < 1 ||
    k > n ||
    k > 100 ||
    capacity < 1 ||
    radius < 0 {
    raise InvalidInput(
      "expected 1..2000 points, matching loads, 1..min(n,100) stations, positive capacity and nonnegative radius",
    )
  }
  let mut total = 0
  for i = 0; i < n; i = i + 1 {
    if x[i] < 0 ||
      x[i] > 1000000 ||
      (i > 0 && x[i] <= x[i - 1]) ||
      weights[i] <= 0 ||
      weights[i] > 1000000000 - total {
      raise InvalidInput(
        "check increasing coordinates in 0..1000000 and positive loads with total <= 1000000000",
      )
    }
    total += weights[i]
  }
}
