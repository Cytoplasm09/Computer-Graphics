module main

import math
import gfx.maths { Frame, Point, Normal }

// `Intersection` holds information about the `Intersection` of `Ray` and `Surface` as
// - `frame`: location and orientation of intersection
// - `material`: material properties of surface at point of intersection
// - `distance`: distance ray traveled to hit surface
// NOTE: set `distance` to `math.inf(1)` to indicate no intersection was found (see `no_intersection` constant)
struct Intersection {
pub:
    // coordinate frame of intersection
    // NOTE: frame.o is the point of intersection, and
    //       frame.z is aligned with normal at point of intersection
    frame    Frame

    // material of surface that was hit
    material  Material

    // distance from ray origin to point of intersection
    // NOTE: infinite distance means no hit; finite distance means hit!
    distance f64 = math.inf(1)
}


/***************************************
 * a no-hit intersection const
 **************************************/

// `no_intersection` is used to indicate that no `Intersection` was found
const no_intersection = Intersection{}

// used  to indicate that no `Intersection` was found
fn Intersection.nothing() Intersection {
    return no_intersection
}




/***************************************
 * convenience getters
 **************************************/

// convenience method to return `Point` of `Intersection` (`frame.o`)
fn (inter Intersection) o() Point {
    return inter.frame.o
}

// convenience method to return `Normal` at point of `Intersection` (`frame.z`)
fn (inter Intersection) normal() Normal {
    return inter.frame.z.as_normal()
}



/***************************************
 * testing and comparison methods
 **************************************/

// `true` if `Intersection` distance is finite (hit)
fn (inter Intersection) hit() bool {
    return math.is_finite(inter.distance)
}

// `true` if `Intersection` distance is infinitely far away (miss)
fn (inter Intersection) miss() bool {
    return math.is_inf(inter.distance, 1)
}

// `true` if `a` is closer than `b`
fn (a Intersection) is_closer(b Intersection) bool {
    return a.distance < b.distance
}

// returns the closer of two given `Intersection`s
fn closer_intersection(a Intersection, b Intersection) Intersection {
    return if a.is_closer(b) { a } else { b }
}

// returns the closer of two given `Intersection`s
fn Intersection.closer(a Intersection, b Intersection) Intersection {
    return if a.is_closer(b) { a } else { b }
}

// found bug in V on 2022.08.15 which is still there 2025.08.01
// when using module import aliasing, the comparator operators cause problems
// fn (a Intersection) < (b Intersection) bool {
//     return a.distance < b.distance
// }
// fn (a Intersection) == (b Intersection) bool {
//     return a.distance == b.distance
// }



