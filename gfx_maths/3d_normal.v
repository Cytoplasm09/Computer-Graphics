module gfx_maths

import math
import rand

// normal in 3D space, defined as being perpendicular to tangents of surface at a point
// NOTE: do not directly create a new `Normal`, but instead use `Normal.new`, because many of the
//       methods assume that the `Normal` has unit length ($x^2 + y^2 + z^2 = 1$)
pub struct Normal {
pub:
    x f64 @[required]
    y f64 @[required]
    z f64 @[required]
}



/*******************************************************
 * constructors
 ******************************************************/

// constructor for `Normal`
// NOTE: components are normalized so `Normal` has unit length
pub fn Normal.new(x f64, y f64, z f64) Normal {
    l := math.sqrt(x*x + y*y + z*z)
    return Normal{ x / l, y / l, z / l }
}

// constructor for a random `Normal`, chosen uniformly at random from a unit sphere
pub fn Normal.rand() Normal {
    mut u := f64(0)
    mut v := f64(0)
    mut l2 := f64(2)
    for l2 > 1 {
        u = 2 * rand.f64() - 1
        v = 2 * rand.f64() - 1
        l2 = u * u + v * v
    }
    s := math.sqrt(1 - l2)
    return Normal{
        x: 2 * u * s,
        y: 2 * v * s,
        z: 1 - 2 * l2,
    }
}



/*******************************************************
 * printing methods
 ******************************************************/

// string repr of `Normal`
pub fn (d Normal) str() string {
    return 'Normal{ $d.x, $d.y, $d.z }'
}


/*******************************************************
 * direction and magnitude/length methods
 ******************************************************/

// magnitude (or length) of `Normal`
// NOTE: will always be 1
pub fn (n Normal) magnitude() f64 {
    return 1
}
// length (or magnitude) of `Normal`
// NOTE: will always be 1
pub fn (n Normal) length() f64 {
    return 1
}

// length squared
// NOTE: will always be 1
pub fn (n Normal) length_squared() f64 {
    return 1
}

// L1 Norm ([Manhattan/Taxicab Norm](https://en.wikipedia.org/wiki/Taxicab_geometry))
pub fn (n Normal) l1_norm() f64 {
    return math.abs(n.x) + math.abs(n.y) + math.abs(n.z)
}

// L2 Norm ([Euclidean Norm](https://en.wikipedia.org/wiki/Norm_(mathematics)#Euclidean_norm))
// NOTE: will always be 1
pub fn (n Normal) l2_norm() f64 {
    return 1
}

// L&infin; Norm ([L-Infinity/Uniform/Maximum Norm](https://en.wikipedia.org/wiki/Uniform_norm))
pub fn (n Normal) linf_norm() f64 {
    return max3(math.abs(n.x), math.abs(n.y), math.abs(n.z))
}



/*******************************************************
 * conversion methods
 ******************************************************/

// converts given `Normal` to `Vector` (same direction, unit length)
pub fn (n Normal) as_vector() Vector {
    return Vector{ n.x, n.y, n.z }
}

// converts given `Normal` to `Direction` (same direction, unit length)
pub fn (n Normal) as_direction() Direction {
    return Direction{ n.x, n.y, n.z }
}

// converts given `Normal` to `Normal` (no change)
pub fn (n Normal) as_normal() Normal {
    return n
}



/*******************************************************
 * interpolation methods
 ******************************************************/

// `average` computes the average of given `Normal` arguments
// NOTE: the output `Normal` is the result of averaging the components and then scaling to unit length.
pub fn (a Normal) average(b Normal) Normal {
    return Normal.new(a.x + b.x, a.y + b.y, a.z + b.z)
}



/*******************************************************
 * arithmetic methods
 ******************************************************/



// computes the dot product (inner product) of two given `Normal`s
// NOTE: will accept `Vector` and `Direction`, treating `Direction` as unit vector
pub fn (a Normal) dot(b VecDirNor) f64 {
    return a.x * b.x + a.y * b.y + a.z * b.z
}

// computes the cross product (outer product) of two given `Normal`s
// NOTE: will accept `Vector` and `Direction`, treating `Direction` as unit vector
pub fn (a Normal) cross(b VecDirNor) Vector {
    return Vector{
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    }
}

// computes the component-wise product of two given `Normal`s
// NOTE: will accept `Vector` and `Direction`, treating `Direction` as unit vector
pub fn (a Normal) mult(b VecDirNor) Vector {
    return Vector{ a.x * b.x, a.y * b.y, a.z * b.z }
}

// computes the component-wise product of the first `Normal` and the inverse of the second
// NOTE: will accept `Vector` and `Direction`, treating `Direction` as unit vector
pub fn (a Normal) div(b VecDirNor) Vector {
    return Vector{ a.x / b.x, a.y / b.y, a.z / b.z }
}

// scales (multiplies) each component by `s`
pub fn (n Normal) scale(s f64) Vector {
    return Vector{ n.x * s, n.y * s, n.z * s }
}

// negates each component (same length, but opposite direction)
pub fn (n Normal) negate() Normal {
    return Normal{ -n.x, -n.y, -n.z }
}

// computes [reflection](https://en.wikipedia.org/wiki/Specular_reflection) of `Normal` about `about`
pub fn (n Normal) reflect(about VecDirNor) Normal {
    v := n.as_vector()
    return v.reflect(about).as_normal()
}


