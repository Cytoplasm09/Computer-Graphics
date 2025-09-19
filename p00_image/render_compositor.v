module main

import gfx.images { Image4 }
import gfx.colors { Color4 }

// type alias for function that composites c0 and c1 into one `Color4`
type Compositor = fn(c0 Color4, c1 Color4) Color4

// render_composite will create an image based on passing corresponding pixels from img_top and img_bot into fn_composite
fn render_composite(img_top Image4, img_bot Image4, fn_composite Compositor) Image4 {
    // make sure two images are the same size
    assert img_top.width() == img_bot.width() && img_top.height() == img_bot.height()
    mut image := Image4.new(img_top.size)
    for y in 0 .. img_top.height() {
        for x in 0 .. img_top.width() {
            c_top := img_top.get_xy(x, y)
            c_bot := img_bot.get_xy(x, y)
            c_comp := fn_composite(c_top, c_bot)
            image.set_xy(x, y, c_comp)
        }
    }
    return image
}

// helper / convenience function that loads two files and computes their differences
// note: this assumes the two files have the same dimensions
fn render_difference(filename0 string, filename1 string) Image4 {
    return render_composite(
        Image4.load_png(filename0),
        Image4.load_png(filename1),
        composite_color_diff
    )
}

