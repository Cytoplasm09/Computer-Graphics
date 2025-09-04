module gfx_maths

import math

// ray in 3D space, which has an origin (`e`) and a direction (`d`)
// NOTE: a couple methods use `t_min` and `t_max` to check if a certain `t` value is within acceptable range
pub struct Ray {
pub:
    e Point      @[required] // origin of `Ray`
    d Direction  @[required] // direction that the `Ray` is pointing
    t_min f64 = 10e-5        // some small epsilon to indicate minimum acceptable t
    t_max f64 = math.inf(1)  // positive inf to indicate the maximum acceptable t
}


/*******************************************************
 * constructor / convenience methods
 ******************************************************/

// constructor of `Ray` originating at `a` and pointing to `b`
// NOTE: `t_max` is set to the distance between `a` and `b`, so `Ray` considers only what is between two given `Point`s
pub fn Ray.to_point(a Point, b Point) Ray {
    return Ray{
        e: a,
        d: a.direction_to(b),
        t_max: a.distance_to(b),
    }
}

// constructor of `Ray` originating at `a` and pointing to `b`
// NOTE: `t_max` is set to the distance between `a` and `b`, so `Ray` considers only what is between two given `Point`s
pub fn (a Point) ray_to(b Point) Ray {
    return Ray.to_point(a, b)
}

// constructor of `Ray` originating at `a` and pointing to `b`
// NOTE: `t_max` is not set, so `Ray` considers what is between two given `Point`s and what is beyond `b`
pub fn Ray.through_point(a Point, b Point) Ray {
    return Ray{ e: a, d: a.direction_to(b) }
}

// constructor of `Ray` originating at `a` and pointing to `b`
// NOTE: `t_max` is not set, so `Ray` considers what is between two given `Point`s and what is beyond `b`
pub fn (a Point) ray_through(b Point) Ray {
    return Ray.through_point(a, b)
}

// constructor of `Ray` originating at `a` and pointing along `d`
pub fn Ray.along_direction(a Point, d Direction) Ray {
    return Ray{ e: a, d: d }
}

// constructor of `Ray` originating at `a` and pointing along `d`
pub fn (a Point) ray_along_direction(d Direction) Ray {
    return Ray.along_direction(a, d)
}

// constructor of `Ray` originating at `a` and pointing along direction on `v`
pub fn Ray.along_vector(a Point, v Vector) Ray {
    return Ray{ e: a, d: v.direction() }
}

// constructor of `Ray` originating at `a` and pointing along direction on `v`
pub fn (a Point) ray_along_vector(v Vector) Ray {
    return Ray.along_vector(a, v)
}



/*******************************************************
 * evaluation and t-related methods
 ******************************************************/

// computes the `Point` that is `t` distance away from origin of `Ray` along its direction
// NOTE: `t` will be clamped to [`t_min`,`t_max`] of `Ray`
pub fn (ray Ray) at(t f64) Point {
    return ray.e.add(ray.d.scale(ray.clamp(t)))
    // return ray.e + ray.d.scale(ray.clamp(t))
}

// clamps given `t` to [`t_min`,`t_max`]
pub fn (r Ray) clamp(t f64) f64 {
    return math.max(r.t_min, math.min(r.t_max, t))
}

// `true` if given `t` is in [`t_min`,`t_max`]
pub fn (r Ray) valid_t(t f64) bool {
    return r.t_min <= t && t <= r.t_max
}

