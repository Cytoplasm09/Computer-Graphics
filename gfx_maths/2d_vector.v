module gfx_maths

import math

// 2D vector where (`x`,`y`) coordinates are ints
pub struct Vector2i {
pub:
    x int
    y int
}

// 2D vector where (`x`,`y`) coordinates are floats
pub struct Vector2 {
pub:
    x f64
    y f64
}

/***************************************
 * constructors and constants
 **************************************/

// creates a 2D vector with `int` coordinates
pub fn Vector2i.new(x int, y int) Vector2i {
    return Vector2i{ x: x, y: y }
}

// creates a 2D vector with `f64` coordinates
pub fn Vector2.new(x f64, y f64) Vector2 {
    return Vector2{ x: x, y: y }
}


/***************************************
 * printing methods
 **************************************/

// string repr of `Vector2`
pub fn (v Vector2) str() string {
    return 'Vector2{ $v.x, $v.y }'
}

// string repr of `Vector2i`
pub fn (v Vector2i) str() string {
    return 'Vector2i{ $v.x, $v.y }'
}

/***************************************
 * direction and magnitude/length methods
 **************************************/

// computes length squared of `vector`
pub fn (vector Vector2) length_squared() f64 {
    return vector.dot(vector)
}

// computes length of `vector`
pub fn (vector Vector2) length() f64 {
    return math.sqrt(vector.length_squared())
}

// computes L1 Norm ([Manhattan/Taxicab Norm](https://en.wikipedia.org/wiki/Taxicab_geometry)) of `vector`
pub fn (vector Vector2) l1_norm() f64 {
    return math.abs(vector.x) + math.abs(vector.y)
}

// computes L2 Norm ([Euclidean Norm](https://en.wikipedia.org/wiki/Norm_(mathematics)#Euclidean_norm)) of `vector`
pub fn (vector Vector2) l2_norm() f64 {
    return vector.length()
}

// computes L&infin; Norm ([L-Infinity/Uniform/Maximum Norm](https://en.wikipedia.org/wiki/Uniform_norm)) of `vector`
pub fn (vector Vector2) linf_norm() f64 {
    return math.max(math.abs(vector.x), math.abs(vector.y))
}

// returns a `Vector2` that is pointing in the same direction as given `Vector2` but has unit length
pub fn (vector Vector2) normalized() Vector2 {
    l := vector.length()
    return Vector2{ vector.x / l, vector.y / l }
}

// returns a `Vector2i` where each component of given `Vector2i` has `math.abs` applied
pub fn (vector Vector2i) abs() Vector2i {
    return Vector2i{ math.abs(vector.x), math.abs(vector.y) }
}

// returns a `Vector2i` where each component of given `Vector2i` has `sign` applied (negative:-1, zero:0, positive:1)
pub fn (vector Vector2i) sign() Vector2i {
    return Vector2i{ sign(vector.x), sign(vector.y) }
}

/***************************************
 * interpolation methods
 **************************************/

// `Vector2.lerp` will linearly interpolate the coordinates of `Vector2`s by `factor`
pub fn Vector2.lerp(from Vector2, to Vector2, factor f64) Vector2 {
    return Vector2{
        from.x * (1.0 - factor) + to.x * factor,
        from.y * (1.0 - factor) + to.y * factor,
    }
}

// `lerp` will linearly interpolate the coordinates of `Vector2`s by `factor`
pub fn (from Vector2) lerp(to Vector2, factor f64) Vector2 {
    return Vector2.lerp(from, to, factor)
}

/***************************************
 * arithmetic methods
 **************************************/

// sum of two `Vector2i`s
pub fn (vector_a Vector2i) add(vector_b Vector2i) Vector2i {
    return Vector2i{ vector_a.x + vector_b.x, vector_a.y + vector_b.y }
}

// sum of two `Vector2i`s
pub fn (vector_a Vector2i) +(vector_b Vector2i) Vector2i {
    return Vector2i{ vector_a.x + vector_b.x, vector_a.y + vector_b.y }
}

// difference of two `Vector2i`s
pub fn (vector_a Vector2i) sub(vector_b Vector2i) Vector2i {
    return Vector2i{ vector_a.x - vector_b.x, vector_a.y - vector_b.y }
}

// difference of two `Vector2i`s
pub fn (vector_a Vector2i) - (vector_b Vector2i) Vector2i {
    return Vector2i{ vector_a.x - vector_b.x, vector_a.y - vector_b.y }
}

// sum of two `Vector2`s
pub fn (vector_a Vector2) add(vector_b Vector2) Vector2 {
    return Vector2{ vector_a.x + vector_b.x, vector_a.y + vector_b.y }
}

// difference of two `Vector2`s
pub fn (vector_a Vector2) sub(vector_b Vector2) Vector2 {
    return Vector2{ vector_a.x - vector_b.x, vector_a.y - vector_b.y }
}

// computes the dot product (inner product) of two given `Vector2`s
pub fn (vector_a Vector2) dot(vector_b Vector2) f64 {
    return vector_a.x * vector_b.x + vector_a.y * vector_b.y
}

// computes the component-wise product of two given `Vector2`s
pub fn (vector_a Vector2) mult(vector_b Vector2) Vector2 {
    return Vector2{ vector_a.x * vector_b.x, vector_a.y * vector_b.y }
}

// scales (multiplies) each component by `s`
pub fn (vector Vector2) scale(s f64) Vector2 {
    return Vector2{ vector.x * s, vector.y * s }
}

// negates each component (same length, but opposite direction)
pub fn (vector Vector2) negate() Vector2 {
    return Vector2{ -vector.x, -vector.y }
}

