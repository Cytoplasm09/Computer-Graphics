module images

import stbi
import colors { Color_u8 }
import maths { Size2i }

/*******************************************************
 * BMP loading and saving functions
 ******************************************************/

// constructor that loads an `Image` (RGB) from a BMP file
pub fn Image.load_bmp(filename string) Image {
    bmp := stbi.load(filename, desired_channels:3) or { panic(err) }
    size := bmp.width * bmp.height
    mut pixels := []Color_u8{ len:size, cap:size }
    unsafe {
        pixels.data = bmp.data
    }
    mut image := Image.new( Size2i{ bmp.width, bmp.height } )
    for y in 0 .. bmp.height {
        for x in 0 .. bmp.width {
            pixel := pixels[y * bmp.width + x]
            c := pixel.as_color()
            image.set_xy(x, y, c)
        }
    }
    return image
}


// saves the `Image` (RGB) to a BMP file
pub fn (image Image) save_bmp(filename string) {
    size := image.width() * image.height()
    mut pixels := []Color_u8{ len:size, cap:size }
    for y in 0 .. image.height() {
        for x in 0 .. image.width() {
            pixels[y * image.width() + x] = image.get_xy(x, y).as_color_u8(1.0)
        }
    }
    stbi.stbi_write_bmp(filename, image.width(), image.height(), 3, pixels.data) or { panic(err) }
}


