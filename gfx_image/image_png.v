module gfx_image

import stbi
import gfx_color
import gfx_maths

/*******************************************************
 * PNG loading and saving functions
 ******************************************************/

// constructor that loads an `Image` (RGB) from a PNG file
pub fn Image.load_png(filename string) Image {
    png := stbi.load(filename, desired_channels:3) or { panic(err) }
    size := png.width * png.height
    mut pixels := []gfx_color.Color_u8{ len:size, cap:size }
    unsafe {
        pixels.data = png.data
    }
    mut image := Image.new( gfx_maths.Size2i{ png.width, png.height } )
    for y in 0 .. png.height {
        for x in 0 .. png.width {
            pixel := pixels[y * png.width + x]
            c := pixel.as_color()
            image.set_xy(x, y, c)
        }
    }
    return image
}

// constructor that loads an `Image4` (RGBA) from a PNG file
pub fn Image4.load_png(filename string) Image4 {
    png := stbi.load(filename, desired_channels:4) or { panic(err) }
    size := png.width * png.height
    mut pixels := []gfx_color.Color4_u8{ len:size, cap:size }
    unsafe {
        pixels.data = png.data
    }
    mut image := Image4.new( gfx_maths.Size2i{ png.width, png.height } )
    for y in 0 .. png.height {
        for x in 0 .. png.width {
            pixel := pixels[y * png.width + x]
            image.set_xy(x, y, pixel.as_color4())
        }
    }
    return image
}


// saves the `Image` (RGB) to a PNG file
pub fn (image Image) save_png(filename string) {
    size := image.width() * image.height()
    mut pixels := []gfx_color.Color_u8{ len:size, cap:size }
    for y in 0 .. image.height() {
        for x in 0 .. image.width() {
            pixels[y * image.width() + x] = image.get_xy(x, y).as_color_u8(1.0)
        }
    }
    stbi.stbi_write_png(filename, image.width(), image.height(), 3, pixels.data, image.width() * 3) or { panic(err) }
}

// saves the `Image4` (RGBA) to a PNG file
pub fn (image Image4) save_png(filename string) {
    size := image.width() * image.height()
    mut pixels := []gfx_color.Color4_u8{ len:size, cap:size }
    for y in 0 .. image.height() {
        for x in 0 .. image.width() {
            pixels[y * image.width() + x] = image.get_xy(x, y).as_color4_u8(1.0)
        }
    }
    stbi.stbi_write_png(filename, image.width(), image.height(), 4, pixels.data, image.width() * 4) or { panic(err) }
}

