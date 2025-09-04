module gfx_maths

import rand

// 2D point where (`x`,`y`) coordinates are ints
pub struct Point2i {
pub:
    x int
    y int
}

// 2D point where (`x`,`y`) coordinates are floats
pub struct Point2 {
pub:
    x f64
    y f64
}

/***************************************
 * constructors and constants
 **************************************/

// `Point2i.new` is a "constructor" method to generate a new `Point2i`
pub fn Point2i.new(x int, y int) Point2i {
    return Point2i{ x, y }
}

// `Point2.new` is a "constructor" method to generate a new `Point2`
pub fn Point2.new(x f64, y f64) Point2 {
    return Point2{ x, y }
}

// `Point2i.rand` is a "constructor" method to generate a random `Point2i` where coordinates are in [`min`, `max`)
pub fn Point2i.rand(min Point2i, max Point2i) Point2i {
    x := rand.int_in_range(min.x, max.x) or { return min }
    y := rand.int_in_range(min.y, max.y) or { return min }
    return Point2i{ x, y }
}

// world origin2 `Point2` (0,0) of 2D world
pub const origin2 = Point2{ 0.0, 0.0 }


/***************************************
 * printing methods
 **************************************/

// string repr of `Point2i`
pub fn (p Point2i) str() string {
    return 'Point2i{ $p.x, $p.y }'
}

// string repr of `Point2`
pub fn (p Point2) str() string {
    return 'Point2{ $p.x, $p.y }'
}




/***************************************
 * interpolation methods
 **************************************/

// `average` computes the average of given `Point2i` arguments
// NOTE: the result will be `Point2i`, which means the components can be off by 0.5.
pub fn (a Point2i) average(b Point2i) Point2i {
    return Point2i{ int((a.x + b.x) / 2), int((a.y + b.y) / 2) }
}

// `Point2.average` computes the average of given `Point2` arguments
pub fn Point2.average(ps ...Point2) Point2 {
    mut x := f64(0)
    mut y := f64(0)
    for p in ps {
        x += p.x
        y += p.y
    }
    return Point2{ x / ps.len, y / ps.len }
}

// `average` computes the average of given `Point2` arguments
pub fn (a Point2) average(b Point2) Point2 {
    return Point2{ (a.x + b.x) / 2, (a.y + b.y) / 2}
}

// `Point2.lerp` will linearly interpolate the coordinates of `Point2`s by `factor`
pub fn Point2.lerp(from Point2, to Point2, factor f64) Point2 {
    return Point2{
        from.x * (1.0 - factor) + to.x * factor,
        from.y * (1.0 - factor) + to.y * factor,
    }
}

// `lerp` will linearly interpolate the coordinates of `Point2`s by `factor`
pub fn (from Point2) lerp(to Point2, factor f64) Point2 {
    return Point2.lerp(from, to, factor)
}


/***************************************
 * comparison methods
 **************************************/

// `true` if `point_a` and `point_b` are exactly the same coordinate
pub fn (point_a Point2i) == (point_b Point2i) bool {
    return point_a.x == point_b.x && point_a.y == point_b.y
}



/***************************************
 * arithmetic methods
 **************************************/

// sum of `point` and `vector` (or displace `point` by `vector`)
pub fn (point Point2i) add(vector Vector2i) Point2i {
    return Point2i{ point.x + vector.x, point.y + vector.y }
}

// compute the `Vector2i` that is `from` &rarr; `to`
pub fn (to Point2i) - (from Point2i) Vector2i {
    return Vector2i{ to.x - from.x, to.y - from.y }
}

// sum of `point` and `vector` negated (or display `point` by -`vector`)
pub fn (point Point2i) sub(vector Vector2i) Point2i {
    return Point2i{ point.x - vector.x, point.y - vector.y }
}


// sum of `point` and `vector` (or displace `point` by `vector`)
pub fn (point Point2) add(vector Vector2) Point2 {
    return Point2{ point.x + vector.x, point.y + vector.y }
}

// sum of `point` and `vector` negated (or display `point` by -`vector`)
pub fn (point Point2) sub(vector Vector2) Point2 {
    return Point2{ point.x - vector.x, point.y - vector.y }
}



/***************************************
 * extra point methods
 **************************************/

// computes `Vector2` that is pointing `from` &rarr; `to` and has length equal to distance between `Point2`s.
pub fn (from Point2) vector_to(to Point2) Vector2 {
    return Vector2{ to.x - from.x, to.y - from.y }
}

// convenience method to return the `x` and `y` components separately
pub fn (point Point2i) xy() (int, int) {
    return point.x, point.y
}

// converts `Point2` to `Point2i` by applying `int` to each component
pub fn (point Point2) as_point2i() Point2i {
    return Point2i{ int(point.x), int(point.y) }
}
