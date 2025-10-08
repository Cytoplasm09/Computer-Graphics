module maths

import math
import rand

// direction in 3D space
// NOTE: do not directly create a new `Direction`, but instead use `Direction.new`, because many of the
//       methods assume that the `Direction` has unit length ($x^2 + y^2 + z^2 = 1$)
pub struct Direction {
pub:
    x f64 @[required]
    y f64 @[required]
    z f64 @[required]
}



/*******************************************************
 * constructors
 ******************************************************/

// constructor for `Direction`
// NOTE: components are normalized so `Direction` has unit length
pub fn Direction.new(x f64, y f64, z f64) Direction {
    l := math.sqrt(x*x + y*y + z*z)
    return Direction{ x / l, y / l, z / l }
}

// `Direction.between_points` returns the `Direction` that is pointing `from` &rarr; `to` with unit length
pub fn Direction.between_points(from Point, to Point) Direction {
    return Direction.new( to.x - from.x, to.y - from.y, to.z - from.z )
}

// constructor for a random `Direction`, chosen uniformly at random from a unit sphere
pub fn Direction.rand() Direction {
    mut u := f64(0)
    mut v := f64(0)
    mut l2 := f64(2)
    for l2 > 1 {
        u = 2 * rand.f64() - 1
        v = 2 * rand.f64() - 1
        l2 = u * u + v * v
    }
    s := math.sqrt(1 - l2)
    return Direction{
        x: 2 * u * s,
        y: 2 * v * s,
        z: 1 - 2 * l2,
    }
}

// major X-axis `Direction` that points in the positive X
pub fn Direction.x_axis() Direction {
    return Direction{ 1, 0, 0 }
}

// major Y-axis `Direction` that points in the positive Y
pub fn Direction.y_axis() Direction {
    return Direction{ 0, 1, 0 }
}

// major Z-axis `Direction` that points in the positive Z
pub fn Direction.z_axis() Direction {
    return Direction{ 0, 0, 1 }
}



/*******************************************************
 * printing methods
 ******************************************************/

// string repr of `Direction`
pub fn (d Direction) str() string {
    return 'Direction{ $d.x, $d.y, $d.z }'
}


/*******************************************************
 * direction and magnitude/length methods
 ******************************************************/

// magnitude (or length) of `Direction`
// NOTE: will always be 1
pub fn (d Direction) magnitude() f64 {
    return 1
}
// length (or magnitude) of `Direction`
// NOTE: will always be 1
pub fn (d Direction) length() f64 {
    return 1
}

// length squared
// NOTE: will always be 1
pub fn (d Direction) length_squared() f64 {
    return 1
}

// L1 Norm ([Manhattan/Taxicab Norm](https://en.wikipedia.org/wiki/Taxicab_geometry))
pub fn (d Direction) l1_norm() f64 {
    return math.abs(d.x) + math.abs(d.y) + math.abs(d.z)
}

// L2 Norm ([Euclidean Norm](https://en.wikipedia.org/wiki/Norm_(mathematics)#Euclidean_norm))
// NOTE: will always be 1
pub fn (d Direction) l2_norm() f64 {
    return 1
}

// L&infin; Norm ([L-Infinity/Uniform/Maximum Norm](https://en.wikipedia.org/wiki/Uniform_norm))
pub fn (d Direction) linf_norm() f64 {
    return max3(math.abs(d.x), math.abs(d.y), math.abs(d.z))
}



/*******************************************************
 * conversion methods
 ******************************************************/

// converts given `Direction` to `Vector` (same direction, unit length)
pub fn (d Direction) as_vector() Vector {
    return Vector{ d.x, d.y, d.z }
}

// converts given `Direction` to `Direction` (no change)
pub fn (d Direction) as_direction() Direction {
    return d
}

// converts given `Direction` to `Normal` (same direction, unit length)
pub fn (d Direction) as_normal() Normal {
    return Normal{ d.x, d.y, d.z }
}




/*******************************************************
 * convenience methods
 ******************************************************/

// computes `Direction` that is pointing `a` &rarr; `b` and has unit length.
pub fn (a Point) direction_to(b Point) Direction {
    return Direction.between_points(a, b)
}


/*******************************************************
 * interpolation methods
 ******************************************************/

// `average` computes the average of given `Direction` arguments
// NOTE: the output `Direction` is the result of averaging the components and then scaling to unit length.
pub fn (a Direction) average(b Direction) Direction {
    return Direction.new(a.x + b.x, a.y + b.y, a.z + b.z)
}

// `angle_to` returns the angle between `Direction`s
pub fn (a Direction) angle_to(b Direction) f64 {
    return math.acos(a.dot(b))
}

// `Direction.lerp` will linearly interpolate the angle between two `Direction`s by `factor`
pub fn Direction.lerp(from Direction, to Direction, factor f64) Direction {
    axis := if math.abs(from.dot(to)) > 0.98 { Direction.rand() } else { from.cross(to).direction() }
    d := axis.cross(from).direction()
    theta := from.angle_to(to) * factor
    return (from.scale(math.cos(theta)) + d.scale(math.sin(theta))).direction()
}

// `lerp` will linearly interpolate the angle between two `Direction`s by `factor`
pub fn (from Direction) lerp(to Direction, factor f64) Direction {
    return Direction.lerp(from, to, factor)
}


/*******************************************************
 * arithmetic methods
 ******************************************************/



// computes the dot product (inner product) of two given `Directions`s
// NOTE: will accept `Vector` and `Normal`, treating `Normal` as unit vector
pub fn (a Direction) dot(b VecDirNor) f64 {
    return a.x * b.x + a.y * b.y + a.z * b.z
}

// computes the cross product (outer product) of two given `Direction`s
// NOTE: will accept `Vector` and `Normal`, treating `Normal` as unit vector
pub fn (a Direction) cross(b VecDirNor) Vector {
    return Vector{
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    }
}

// computes the component-wise product of two given `Direction`s
// NOTE: will accept `Vector` and `Normal`, treating `Normal` as unit vector
pub fn (a Direction) mult(b VecDirNor) Vector {
    return Vector{ a.x * b.x, a.y * b.y, a.z * b.z }
}

// computes the component-wise product of the first `Direction` and the inverse of the second
// NOTE: will accept `Vector` and `Normal`, treating `Normal` as unit vector
pub fn (a Direction) div(b VecDirNor) Vector {
    return Vector{ a.x / b.x, a.y / b.y, a.z / b.z }
}

// scales (multiplies) each component by `s`
pub fn (d Direction) scale(s f64) Vector {
    return Vector{ d.x * s, d.y * s, d.z * s }
}

// negates each component (same length, but opposite direction)
pub fn (d Direction) negate() Direction {
    return Direction{ -d.x, -d.y, -d.z }
}

// computes [reflection](https://en.wikipedia.org/wiki/Specular_reflection) of `Direction` about `about`
pub fn (d Direction) reflect(about VecDirNor) Direction {
    v := d.as_vector()
    return v.reflect(about).as_direction()
}



