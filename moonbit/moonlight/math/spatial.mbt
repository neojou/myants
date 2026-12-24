///|
// corresponds to kool 0.19.0 math.Ray
pub(all) struct Ray {
  origin : Vec3
  direction : Vec3
}

///|
pub fn Ray::new(origin : Vec3, direction : Vec3) -> Ray {
  { origin, direction, }
}

///|
pub fn Ray::at(self : Ray, t : Float) -> Vec3 {
  self.origin + self.direction.scale(t)
}

///|
// corresponds to kool 0.19.0 math.spatial.BoundingBox
pub(all) struct Aabb {
  min : Vec3
  max : Vec3
}

///|
pub fn Aabb::new(min : Vec3, max : Vec3) -> Aabb {
  { min, max, }
}

///|
pub fn Aabb::contains_point(self : Aabb, point : Vec3) -> Bool {
  point.x >= self.min.x &&
  point.x <= self.max.x &&
  point.y >= self.min.y &&
  point.y <= self.max.y &&
  point.z >= self.min.z &&
  point.z <= self.max.z
}

///|
fn smaller(a : Float, b : Float) -> Float {
  if a < b {
    a
  } else {
    b
  }
}

///|
fn larger(a : Float, b : Float) -> Float {
  if a > b {
    a
  } else {
    b
  }
}

///|
pub fn Aabb::union(self : Aabb, other : Aabb) -> Aabb {
  {
    min: Vec3::new(
      smaller(self.min.x, other.min.x),
      smaller(self.min.y, other.min.y),
      smaller(self.min.z, other.min.z),
    ),
    max: Vec3::new(
      larger(self.max.x, other.max.x),
      larger(self.max.y, other.max.y),
      larger(self.max.z, other.max.z),
    ),
  }
}

///|
/// Smallest `t >= 0` where the ray hits the box. `None` on a miss.
/// A ray that starts inside the box hits at `t = 0`.
pub fn Ray::intersect_aabb(self : Ray, bounds : Aabb) -> Float? {
  let eps : Float = 0.00000001
  let huge : Float = 1000000000.0
  let zero : Float = 0.0
  let miss : (Bool, Float, Float) = (false, zero, zero)
  let step1 = slab(
    self.origin.x,
    self.direction.x,
    bounds.min.x,
    bounds.max.x,
    eps,
    zero,
    huge,
  )
  let step2 = match step1 {
    (false, _, _) => miss
    (true, tmin, tmax) =>
      slab(
        self.origin.y,
        self.direction.y,
        bounds.min.y,
        bounds.max.y,
        eps,
        tmin,
        tmax,
      )
  }
  let step3 = match step2 {
    (false, _, _) => miss
    (true, tmin, tmax) =>
      slab(
        self.origin.z,
        self.direction.z,
        bounds.min.z,
        bounds.max.z,
        eps,
        tmin,
        tmax,
      )
  }
  match step3 {
    (false, _, _) => None
    (true, tmin, tmax) =>
      if tmax < 0.0 {
        None
      } else if tmin >= 0.0 {
        Some(tmin)
      } else {
        Some(0.0)
      }
  }
}

///|
fn slab(
  origin : Float,
  direction : Float,
  min : Float,
  max : Float,
  eps : Float,
  tmin : Float,
  tmax : Float,
) -> (Bool, Float, Float) {
  if direction.abs() <= eps {
    if origin < min || origin > max {
      (false, tmin, tmax)
    } else {
      (true, tmin, tmax)
    }
  } else {
    let mut t1 = (min - origin) / direction
    let mut t2 = (max - origin) / direction
    if t1 > t2 {
      let swap = t1
      t1 = t2
      t2 = swap
    }
    let next_min = if t1 > tmin { t1 } else { tmin }
    let next_max = if t2 < tmax { t2 } else { tmax }
    if next_min > next_max {
      (false, next_min, next_max)
    } else {
      (true, next_min, next_max)
    }
  }
}
