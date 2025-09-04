module gfx_maths

import math

// vector in 3D space
pub struct Vector {
pub:
    x f64 @[required]
    y f64 @[required]
    z f64 @[required]
}



/************************************************
 * convenience sum types
 ************************************************/

// a sum type of Vector and Direction
type VecDir = Vector | Direction
// a sum type of Vector, Direction, and Normal
type VecDirNor = Vector | Direction | Normal
// a sum type of Direction and Normal
type DirNor = Direction | Normal



/*******************************************************
 * constructors
 ******************************************************/

// constructor for `Vector`
pub fn Vector.new(x f64, y f64, z f64) Vector {
    return Vector{ x, y, z }
}

// returns the `Vector` that is pointing `from` &rarr; `to` with length equal to distance between `Point`s
pub fn Vector.between_points(from Point, to Point) Vector {
    return Vector.new( to.x - from.x, to.y - from.y, to.z - from.z )
}




/*******************************************************
 * printing methods
 ******************************************************/

// string repr of `Vector`
pub fn (v Vector) str() string {
    return 'Vector{ $v.x, $v.y, $v.z }'
}



/*******************************************************
 * direction and magnitude/length methods
 ******************************************************/

// returns a `Direction` that is pointing in the same direction as given `Vector`
pub fn (v Vector) direction() Direction {
    return Direction.new(v.x, v.y, v.z)
}

pub fn (v VecDirNor) direction() Direction {
    return Direction.new(v.x, v.y, v.z)
}

pub fn (v VecDir) direction() Direction {
    return Direction.new(v.x, v.y, v.z)
}

// magnitude (or length) of `Vector`
// NOTE: will always be non-negative
pub fn (v Vector) magnitude() f64 {
    return v.length()
}
// length (or magnitude) of `Vector`
// NOTE: will always be non-negative
pub fn (v Vector) length() f64 {
    return math.sqrt(v.length_squared())
}

// length squared
pub fn (v Vector) length_squared() f64 {
    // same as: return v.dot(v)
    return v.x * v.x + v.y * v.y + v.z * v.z
}

// L1 Norm ([Manhattan/Taxicab Norm](https://en.wikipedia.org/wiki/Taxicab_geometry))
pub fn (v Vector) l1_norm() f64 {
    return math.abs(v.x) + math.abs(v.y) + math.abs(v.z)
}

// L2 Norm ([Euclidean Norm](https://en.wikipedia.org/wiki/Norm_(mathematics)#Euclidean_norm))
pub fn (v Vector) l2_norm() f64 {
    return v.length()
}

// L&infin; Norm ([L-Infinity/Uniform/Maximum Norm](https://en.wikipedia.org/wiki/Uniform_norm))
pub fn (v Vector) linf_norm() f64 {
    return max3(math.abs(v.x), math.abs(v.y), math.abs(v.z))
}

// returns a `Vector` that is pointing in the same direction as given `Vector` but has unit length
pub fn (v Vector) normalized() Vector {
    l := v.length()
    return Vector{ v.x / l, v.y / l, v.z / l }
}


/*******************************************************
 * conversion methods
 ******************************************************/

// converts given `Vector` to `Vector` (no change)
pub fn (v Vector) as_vector() Vector {
    return v
}

// converts given `Vector` to `Vector` (no change)
pub fn (v VecDir) as_vector() Vector {
    return Vector.new(v.x, v.y, v.z)
}

// converts given `Vector` to `Direction` (pointing same direction but unit length)
pub fn (v Vector) as_direction() Direction {
    return Direction.new(v.x, v.y, v.z)
}

// converts given `Vector` to `Normal` (pointing same direction but unit length)
pub fn (v Vector) as_normal() Normal {
    return Normal.new(v.x, v.y, v.z)
}


// converts `vdn` to `Vector`
pub fn (vdn VecDirNor) as_vector() Vector {
    match vdn {
        Vector    { return vdn.as_vector() }
        Direction { return vdn.as_vector() }
        Normal    { return vdn.as_vector() }
    }
}
// converts `vdn` to `Direction`
pub fn (vdn VecDirNor) as_direction() Direction {
    match vdn {
        Vector    { return vdn.as_direction() }
        Direction { return vdn.as_direction() }
        Normal    { return vdn.as_direction() }
    }
}
// converts `vdn` to `Normal`
pub fn (vdn VecDirNor) as_normal() Normal {
    match vdn {
        Vector    { return vdn.as_normal() }
        Direction { return vdn.as_normal() }
        Normal    { return vdn.as_normal() }
    }
}



/*******************************************************
 * convenience methods
 ******************************************************/

// computes `Vector` that is pointing `a` &rarr; `b` and has length equal to distance between `Point`s.
pub fn (a Point) vector_to(b Point) Vector {
    return Vector.between_points(a, b)
}


/*******************************************************
 * interpolation methods
 ******************************************************/

// `average` computes the average of given `Vector` arguments
pub fn (a Vector) average(b Vector) Vector {
    return Vector{ (a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2 }
}

// `Vector.lerp` will linearly interpolate the coordinates of `Vector`s by `factor`
pub fn Vector.lerp(from Vector, to Vector, factor f64) Vector {
    return Vector{
        from.x * (1.0 - factor) + to.x * factor,
        from.y * (1.0 - factor) + to.y * factor,
        from.z * (1.0 - factor) + to.z * factor,
    }
}
// `lerp` will linearly interpolate the coordinates of `Vector`s by `factor`
pub fn (from Vector) lerp(to Vector, factor f64) Vector {
    return Vector.lerp(from, to, factor)
}



/*******************************************************
 * arithmetic methods
 ******************************************************/



// add one `Vector` to another.
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a VecDirNor) add(b VecDirNor) Vector {
    return Vector{ a.x + b.x, a.y + b.y, a.z + b.z }
}

// subtracts one `Vector` from another.
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a VecDirNor) sub(b VecDirNor) Vector {
    return Vector{ a.x - b.x, a.y - b.y, a.z - b.z }
}

// add one `Vector` to another.
// NOTE: due to limitations in vlang, can only use `+` operator on `Vector` and `Vector`.
//       if applying to `Direction` or `Normal`, either use the `add` method or convert to `Vector`.
pub fn (a Vector) + (b Vector) Vector {
    return Vector{ a.x + b.x, a.y + b.y, a.z + b.z }
}

// subtracts one `Vector` from another.
// NOTE: due to limitations in vlang, can only use `-` operator on `Vector` and `Vector`.
//       if applying to `Direction` or `Normal`, either use the `sub` method or convert to `Vector`.
pub fn (a Vector) - (b Vector) Vector {
    return Vector{ a.x - b.x, a.y - b.y, a.z - b.z }
}

// computes the dot product (inner product) of two given `Vector`s
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a Vector) dot(b VecDirNor) f64 {
    return a.x * b.x + a.y * b.y + a.z * b.z
}

// computes the cross product (outer product) of two given `Vector`s
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a Vector) cross(b VecDirNor) Vector {
    return Vector{
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    }
}

pub fn (a VecDir) cross(b VecDirNor) Vector {
    return Vector{
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    }
}

pub fn (a VecDirNor) cross(b VecDirNor) Vector {
    return Vector{
        a.y * b.z - a.z * b.y,
        a.z * b.x - a.x * b.z,
        a.x * b.y - a.y * b.x,
    }
}


// computes the component-wise product of two given `Vector`s
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a Vector) mult(b VecDirNor) Vector {
    return Vector{ a.x * b.x, a.y * b.y, a.z * b.z }
}

// computes the component-wise product of the first `Vector` and the inverse of the second
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (a Vector) div(b VecDirNor) Vector {
    return Vector{ a.x / b.x, a.y / b.y, a.z / b.z }
}

// scales (multiplies) each component by `s`
pub fn (a Vector) scale(s f64) Vector {
    return Vector{ a.x * s, a.y * s, a.z * s }
}

// scales (multiplies) each component by `s`
pub fn (v VecDirNor) scale(s f64) Vector {
    return Vector{ v.x * s, v.y * s, v.z * s }
}

// negates each component (same length, but opposite direction)
pub fn (v Vector) negate() Vector {
    return Vector{ -v.x, -v.y, -v.z }
}

// computes [reflection](https://en.wikipedia.org/wiki/Specular_reflection) of `Vector` about `about`
// see https://www.desmos.com/geometry/pnrrzqbjsy
pub fn (v Vector) reflect(about VecDirNor) Vector {
    n := about.as_direction()
    return v.negate() + n.scale(2.0 * v.dot(n))
}

