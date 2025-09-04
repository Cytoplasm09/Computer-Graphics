module gfx_maths

import math
import rand

// `min3` returns the minimum of the three arguments
pub fn min3[T](a T, b T, c T) T {
    return math.min(a, math.min(b, c))
}

// `max3` returns the maximum of the three arguments
pub fn max3[T](a T, b T, c T) T {
    return math.max(a, math.max(b, c))
}

// `rand_int_in_range` is a convenience function to return a random int in [`min`, `max`)
pub fn rand_int_in_range(min int, max int) int {
    a, b := math.min(min, max), math.max(min, max)
    return rand.int_in_range(a, b) or { return min }
}

// `sign` returns `-1` if argument is negative, `0` if zero, and `1` if positive
pub fn sign[T](v T) i8 {
    if v < 0 { return -1 }
    if v > 0 { return 1 }
    return 0
}

