module gfx_maths

import math

// point in 3D space
pub struct Point {
pub:
    x f64 @[required]
    y f64 @[required]
    z f64 @[required]
}


/*******************************************************
 * constructors
 ******************************************************/

// constructor for `Point`
pub fn Point.new(x f64, y f64, z f64) Point {
    return Point{ x, y, z }
}

/*******************************************************
 * printing methods
 ******************************************************/

// string repr of `Point`
pub fn (v Point) str() string {
    return 'Point{ $v.x, $v.y, $v.z }'
}

/*******************************************************
 * interpolation methods
 ******************************************************/


// `Point.average` computes the average of given `Point` arguments
pub fn Point.average(ps ...Point) Point {
    mut x := f64(0)
    mut y := f64(0)
    mut z := f64(0)
    for p in ps {
        x += p.x
        y += p.y
        z += p.z
    }
    return Point{ x / ps.len, y / ps.len, z / ps.len }
}

// `average` computes the average of given `Point` arguments
pub fn (a Point) average(b Point) Point {
    return Point{
        (a.x + b.x) / 2,
        (a.y + b.y) / 2,
        (a.z + b.z) / 2,
    }
}


// `Point.lerp` will linearly interpolate the coordinates of `Point`s by `factor`
pub fn Point.lerp(from Point, to Point, factor f64) Point {
    return Point{
        from.x * (1.0 - factor) + to.x * factor,
        from.y * (1.0 - factor) + to.y * factor,
        from.z * (1.0 - factor) + to.z * factor,
    }
}

// `lerp` will linearly interpolate the coordinates of `Point`s by `factor`
pub fn (from Point) lerp(to Point, factor f64) Point {
    return Point.lerp(to, from, factor)
}


/*******************************************************
 * arithmetic methods
 ******************************************************/

// adds a `Vector` to a `Point` (displacing the `Point`).
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (p Point) add(v VecDirNor) Point {
    return Point{ p.x + v.x, p.y + v.y, p.z + v.z }
}

// subtracts a `Vector` from a `Point` (displacing the `Point`).
// NOTE: will accept `Direction` and `Normal`, treating them as unit vectors
pub fn (p Point) sub(v VecDirNor) Point {
    return Point{ p.x - v.x, p.y - v.y, p.z - v.z }
}

// subtracts one `Point` from another, computing the `Vector` from first `Point` to second.
// NOTE: due to limitations in vlang, can only use `-` operator on `Point` and `Point`.
//       if applying to `Vector`, `Direction`, or `Normal`, use the `sub` method.
pub fn (a Point) - (b Point) Vector {
    return Vector{ a.x - b.x, a.y - b.y, a.z - b.z }
}



/*******************************************************
 * convenience methods
 ******************************************************/

// computes distance between two given `Point`s
pub fn (a Point) distance_to(b Point) f64 {
    return math.sqrt( a.distance_squared_to(b) )
}

// computes distance squared between two given `Point`s
pub fn (a Point) distance_squared_to(b Point) f64 {
    return (
        (a.x - b.x) * (a.x - b.x) +
        (a.y - b.y) * (a.y - b.y) +
        (a.z - b.z) * (a.z - b.z)
    )
}



