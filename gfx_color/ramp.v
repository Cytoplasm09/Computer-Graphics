module gfx_color

import math

// `ColorRamp` holds an array of `Color`s in order to interpolate inbetween `Color`s.
// Assumes each `Color` is located at increasing integer positions starting at 0, with the `Color`s repeating forever.
pub struct ColorRamp {
pub:
    colors []Color
}

// `ramp` is a particular sequence of `Color`s stored as a `ColorRamp` as suggested on
// [stackoverflow](https://stackoverflow.com/questions/16500656/which-color-gradient-is-used-to-color-mandelbrot-in-wikipedia#answer-16505538)
// that is good for visualizing Mandelbrot.
pub const ramp = ColorRamp{
    colors: [
        Color.from_int( 66,  30,  15), // brown 3
        Color.from_int( 25,   7,  26), // dark violet
        Color.from_int(  9,   1,  47), // darkest blue
        Color.from_int(  4,   4,  73), // blue 5
        Color.from_int(  0,   7, 100), // blue 4
        Color.from_int( 12,  44, 138), // blue 3
        Color.from_int( 24,  82, 177), // blue 2
        Color.from_int( 57, 125, 209), // blue 1
        Color.from_int(134, 181, 229), // blue 0
        Color.from_int(211, 236, 248), // lightest blue
        Color.from_int(241, 233, 191), // lightest yellow
        Color.from_int(248, 201,  95), // light yellow
        Color.from_int(255, 170,   0), // dirty yellow
        Color.from_int(204, 128,   0), // brown 0
        Color.from_int(153,  87,   0), // brown 1
        Color.from_int(106,  52,   3), // brown 2
    ]
}


// convenience function to get count of `Color`s in `ColorRamp`
pub fn (colorramp ColorRamp) len() int {
    return colorramp.colors.len
}

// interpolates the `Color` based on given `loc`.
// each `Color` in `ColorRamp` is interpreted to be at integer locations (i.e., 0, 1, 2, and so on).
// the output `Color` is an interpolation of the two `Color`s that `loc` is between
// for example, if `loc=1.5`, then the final `Color` is half-way between `Color`s at locations 1 and 2.
// NOTE: `loc` is first mod'ed by the size of `ColorRamp`.
//       in other words, the `Color`s in the `ColorRamp` repeat.
pub fn (colorramp ColorRamp) color(loc f64) Color {
    if colorramp.colors.len == 0 { return Color.black() }
    wrappedloc := math.fmod(loc, f64(colorramp.len()))
    index := int(wrappedloc)
    blend := wrappedloc - f64(index)
    below := colorramp.colors[index]
    above := colorramp.colors[(index+1) % colorramp.len()]
    return below.lerp(above, blend)
}
