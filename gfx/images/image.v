module images

import os
import math
import maths { Size2i, Point2i }
import colors { Color, Color4 }


// `Image` stores red, green, and blue values for each pixel.
// NOTE: must create using `Image.new` method.
// NOTE: x increases left to right, and y increases top to bottom.
@[noinit]
pub struct Image {
pub:
    size Size2i @[required]
mut:
    data [][]Color      // row-major ordering
}

// `Image4` stores red, green, blue, and alpha values for each pixel.
// NOTE: must create using `Image4.new` method.
// NOTE: x increases left to right, and y increases top to bottom.
@[noinit]
pub struct Image4 {
pub:
    size Size2i @[required]
mut:
    data [][]Color4     // row-major ordering
}



/*******************************************************
 * image generation functions
 ******************************************************/

// constructor for creating a blank `Image` (fully black)
pub fn Image.new(size Size2i) Image {
    mut image := Image{ size: size }
    image.clear()
    return image
}

// constructor for creating a blank `Image4` (fully opaque black)
pub fn Image4.new(size Size2i) Image4 {
    mut image := Image4{ size: size }
    image.clear()
    return image
}

// load Image from file based on extension
pub fn Image.load(filename string) Image {
    return match os.file_ext(filename) {
        '.png' { Image.load_png(filename) }
        '.jpg' { Image.load_jpg(filename) }
        '.bmp' { Image.load_bmp(filename) }
        '.ppm' { Image.load_netpbm(filename) }
        else { panic("Unhandled extension: " + os.file_ext(filename)) }
    }
}

// save Image to file based on extension
pub fn (image Image) save(filename string) {
    match os.file_ext(filename) {
        '.png' { image.save_png(filename) }
        '.jpg' { image.save_jpg(filename) }
        '.bmp' { image.save_bmp(filename) }
        '.ppm' { save_netpbm_image(image:image, filename:filename, with_alpha:false) }
        else { panic("Unhandled extension: " + os.file_ext(filename)) }
    }
}

// load Image from file based on extension
pub fn Image4.load(filename string) Image4 {
    return match os.file_ext(filename) {
        '.png' { Image4.load_png(filename) }
        '.ppm' { Image4.load_netpbm(filename:filename) }
        //'.jpg' { Image.load_jpg(filename) }
        //'.bmp' { Image.load_bmp(filename) }
        else { panic("Unhandled extension: " + os.file_ext(filename)) }
    }
}

// save Image to file based on extension
pub fn (image Image4) save(filename string) {
    match os.file_ext(filename) {
        '.png' { image.save_png(filename) }
        '.ppm' { save_netpbm_image(image4:image, filename:filename, with_alpha:true) }
        //'.jpg' { image.save_jpg(filename) }
        //'.bmp' { image.save_bmp(filename) }
        else { panic("Unhandled extension: " + os.file_ext(filename)) }
    }
}

// constructor that creates a certain `Image4` example
pub fn Image4.render_image0(size Size2i) Image4 {
    w, h := size.width, size.height
    wh, hh := f64(w) / 2.0, f64(h) / 2.0
    mrad := math.min(wh, hh)
    radii := [
        mrad * (205.0 / 256.0),
        mrad * (200.0 / 256.0),
        mrad * (150.0 / 256.0),
        mrad * (145.0 / 256.0),
        mrad * (100.0 / 256.0),
    ]
    mut image := Image4.new(size)
    mut r, mut g, mut b, mut a := f64(0), f64(0), f64(0), f64(0)
    for y in 0..h {
        for x in 0..w {
            rad := math.sqrt(math.pow(x - wh, 2.0) + math.pow(y - hh, 2.0))
            if      rad > radii[0] { r,g,b,a = 0.0, 1.0, 0.0, 0.0 }
            else if rad > radii[1] { r,g,b,a = 0.0, 0.0, 0.0, 1.0 }
            else if rad > radii[2] { r,g,b,a = 1.0, 1.0, 1.0, 1.0 }
            else if rad > radii[3] { r,g,b,a = 0.0, 0.0, 0.0, 1.0 }
            else if rad > radii[4] { r,g,b,a = 0.2, 0.2, 0.8, 0.5 }
            else                   { r,g,b,a = 1.0, 1.0, 1.0, (x+y)%2 }
            image.set_xy(x, y, Color4{ r, g, b, a })
        }
    }
    return image
}

// constructor that creates a certain `Image4` example
// NOTE: if `alpha` is `false`, the image is fully opaque.  if `alpha` is `true`, then the image will not be fully opaque.
pub fn Image4.render_image1(size Size2i, alpha bool) Image4 {
    w, h := size.width, size.height
    hh := f64(h) / 2.0
    mut image := Image4.new(size)
    mut r, mut g, mut b, mut a := f64(0), f64(0), f64(0), f64(0)
    for y in 0..h {
        for x in 0..w {
            v := math.abs(math.sin((y - hh) / hh * math.pi / 2.0))
            checker := int(math.fmod(
                math.floor(x * 20.0 / f64(w)) + math.floor(math.asin((y - hh) / hh) * 20.0 / (math.pi / 2.0)),
                2.0
            ))
            if checker == 0 { r,g,b = 1.0, 0.1, 0.1 }
            else            { r,g,b = 0.1, 1.0, 0.1 }
            a = if alpha { math.pow(v, 2.0) } else { 1.0 }
            image.set_xy(x, y, Color4{ r, g, b, a })
        }
    }
    return image
}

// constructor that creates a certain `Image4` example
// NOTE: if `alpha` is `false`, the image is fully opaque.  if `alpha` is `true`, then the image will not be fully opaque.
pub fn Image4.render_image2(size Size2i, alpha bool) Image4 {
    w, h := size.width, size.height
    w4 := w / 4
    m0, m1 := 4.0 / 255.0, 0.1 / 255.0
    mut image := Image4.render_image1(size, alpha)
    for y in 0 .. h {
        v := f64(y) / f64(h)
        for x in 0 .. w4 {
            u := f64(x) / f64(w)
            f := (1.0 - f64(x) / f64(w4))
            c0 := image.get_xy(x, y)
            image.set_xy(x, y, Color4{ c0.r + m0 * f * math.cos(u * math.pi * 2.0), c0.g, c0.b + m1 * f * math.sin(v * math.pi * 5.0), c0.a })
            c1 := image.get_xy(w - 1 - x, y)
            image.set_xy(w - 1 - x, y, Color4{ c1.r + m1 * math.abs(f) * math.cos(u * math.pi * 7.0), c1.g, c1.b + m0 * math.abs(f) * math.sin(v * math.pi * 3.0), c1.a })
        }
    }

    min, max := Point2i{w4, 0}, Point2i{w - w4, h}
    for _ in 0 .. 1000 {
        p := Point2i.rand(min, max)
        c := image.get(p)
        image.set(p, Color4{ c.r, c.g, c.b + (1.0 / 255.0), c.a })
    }
    return image
}




/*******************************************************
 * convenience getter methods
 ******************************************************/

// returns `width` of `image`
pub fn (image Image) width() int {
    return image.size.width
}

// returns `height` of `image`
pub fn (image Image) height() int {
    return image.size.height
}

// returns `width` of `image`
pub fn (image Image4) width() int {
    return image.size.width
}

// returns `height` of `image`
pub fn (image Image4) height() int {
    return image.size.height
}


/*******************************************************
 * initializing and clearing methods
 ******************************************************/

// clears `image` to be fully black
pub fn (mut image Image) clear() {
    image.data = [][] Color {
        len: image.size.height,
        init: [] Color {
            len: image.size.width
        }
    }
}

// clears `image` to be fully opaque black
pub fn (mut image Image4) clear() {
    image.data = [][] Color4 {
        len: image.size.height,
        init: [] Color4 {
            len: image.size.width
        }
    }
}



/*******************************************************
 * pixel setter and getter methods
 ******************************************************/

// returns `Color` of pixel in `image` at given `point`
// NOTE: returns black if `point` is outside the `image`
pub fn (image Image) get(point Point2i) Color {
    return if image.is_within(point) { image.data[point.y][point.x] } else { Color.black() }
}

// returns `Color` of pixel in `image` at given (`x`,`y`)
// NOTE: returns black if (`x`,`y`) is outside the `image`
pub fn (image Image) get_xy(x int, y int) Color {
    return if image.is_within_xy(x,y) { image.data[y][x] } else { Color.black() }
}

// returns `Color4` of pixel in `image` at given `point`
// NOTE: returns fully opaque black if `point` is outside the `image`
// NOTE: returned color will always be fully opaque
pub fn (image Image) get_color4(point Point2i) Color4 {
    return if image.is_within(point) { image.data[point.y][point.x].as_color4() } else { Color4.black() }
}

// returns `Color4` of pixel in `image` at given (`x`, `y`)
// NOTE: returns fully opaque black if (`x`,`y`) is outside the `image`
// NOTE: returned color will always be fully opaque
pub fn (image Image) get_xy_color4(x int, y int) Color4 {
    return if image.is_within_xy(x,y) { image.data[y][x].as_color4() } else { Color4.black() }
}


// returns `Color4` of pixel in `image` at given `point`
// NOTE: returns fully opaque black if `point` is outside the `image`
pub fn (image Image4) get(point Point2i) Color4 {
    return if image.is_within(point) { image.data[point.y][point.x] } else { Color4.black() }
}

// returns `Color4` of pixel in `image` at given (`x`,`y`)
// NOTE: returns fully opaque black if (`x`,`y`) is outside the `image`
pub fn (image Image4) get_xy(x int, y int) Color4 {
    return if image.is_within_xy(x,y) { image.data[y][x] } else { Color4.black() }
}

// returns `Color` of pixel in `image` at given `point`
// NOTE: returns black if `point` is outside the `image`
// NOTE: return color will ignore and drop any transparency of pixel
pub fn (image Image4) get_color(point Point2i) Color {
    return if image.is_within(point) { image.data[point.y][point.x].as_color() } else { Color.black() }
}

// returns `Color` of pixel in `image` at given (`x`,`y`)
// NOTE: returns black if (`x`,`y`) is outside the `image`
// NOTE: return color will ignore and drop any transparency of pixel
pub fn (image Image4) get_xy_color(x int, y int) Color {
    return if image.is_within_xy(x,y) { image.data[y][x].as_color() } else { Color.black() }
}

// sets `Color` of pixel in `image` at given `point`
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image) set(point Point2i, color Color) {
    image.set_xy(point.x, point.y, color)
}

// sets `Color` of pixel in `image` at given (`x`,`y`)
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image) set_xy(x int, y int, color Color) {
    if !image.is_within_xy(x,y) { return }
    image.data[y][x] = color
}

// sets `Color4` of pixel in `image` at given `point`
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image4) set(point Point2i, color Color4) {
    image.set_xy(point.x, point.y, color)
}

// sets `Color4` of pixel in `image` at given (`x`,`y`)
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image4) set_xy(x int, y int, color Color4) {
    if !image.is_within_xy(x,y) { return }
    image.data[y][x] = color
}

// sets fully opaque `Color` of pixel in `image` at given `point`
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image4) set_color(point Point2i, color Color) {
    image.set_xy(point.x, point.y, color.as_color4())
}

// sets fully opaque `Color` of pixel in `image` at given (`x`,`y`)
// NOTE: method will return immediately if `point` is outside the `image` (no error)
pub fn (mut image Image4) set_xy_color(x int, y int, color Color) {
    if !image.is_within_xy(x,y) { return }
    image.data[y][x] = color.as_color4()
}

// returns `true` if given `point` is within size of `image`
pub fn (image Image) is_within(point Point2i) bool {
    return image.is_within_xy(point.x, point.y)
}

// returns `true` if given (`x`,`y`) is within size of `image`
pub fn (image Image) is_within_xy(x int, y int) bool {
    return x >= 0 && x < image.size.width && y >= 0 && y < image.size.height
}

// returns `true` if given `point` is within size of `image`
pub fn (image Image4) is_within(point Point2i) bool {
    return image.is_within_xy(point.x, point.y)
}

// returns `true` if given (`x`,`y`) is within size of `image`
pub fn (image Image4) is_within_xy(x int, y int) bool {
    return x >= 0 && x < image.size.width && y >= 0 && y < image.size.height
}
