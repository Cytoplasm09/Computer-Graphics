module maths

// describes the `width` and `height` of something, both lengths are ints
pub struct Size2i {
pub:
    width  int @[required]
    height int @[required]
}

// describes the `width` and `height` of something, both lengths are floats
pub struct Size2 {
pub:
    width  f64 @[required]
    height f64 @[required]
}


/***************************************
 * constructors and constants
 **************************************/

// constructor for `Size2`
pub fn Size2.new(width f64, height f64) Size2 {
    return Size2{ width: width, height: height }
}

// constructor for `Size2i`
pub fn Size2i.new(width int, height int) Size2i {
    return Size2i{ width: width, height: height }
}


// scaling function for `Size2`
pub fn (size Size2) scale(factor f64) Size2 {
    return Size2{
        width:  size.width  * factor
        height: size.height * factor
    }
}
