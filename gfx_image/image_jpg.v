module gfx_image

import stbi
import gfx_color
import gfx_maths

/*******************************************************
 * JPG loading and saving functions
 * IMPORTANT: JPG does not support alpha channel
 ******************************************************/

// constructor that loads an `Image` (RGB) from a JPG file
pub fn Image.load_jpg(filename string) Image {
    jpg := stbi.load(filename, desired_channels:3) or { panic(err) }
    size := jpg.width * jpg.height
    mut pixels := []gfx_color.Color_u8{ len:size, cap:size }
    unsafe {
        pixels.data = jpg.data
    }
    mut image := Image.new( gfx_maths.Size2i{ jpg.width, jpg.height } )
    for y in 0 .. jpg.height {
        for x in 0 .. jpg.width {
            pixel := pixels[y * jpg.width + x]
            c := pixel.as_color()
            image.set_xy(x, y, c)
        }
    }
    return image
}


// saves the `Image` (RGB) to a JPG file
pub fn (image Image) save_jpg(filename string) {
    size := image.width() * image.height()
    mut pixels := []gfx_color.Color_u8{ len:size, cap:size }
    for y in 0 .. image.height() {
        for x in 0 .. image.width() {
            pixels[y * image.width() + x] = image.get_xy(x, y).as_color_u8(1.0)
        }
    }
    stbi.stbi_write_jpg(
        filename,
        image.width(),
        image.height(),
        3,
        pixels.data,
        image.width() * 3
    ) or { panic(err) }
}
