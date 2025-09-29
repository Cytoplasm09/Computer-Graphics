module main

import gfx.images { Image4 }
import gfx.colors { Color4 }
import gfx.maths { Point2i }

// type alias for function that composites c0 and c1 into one `Color4`
type Compositor = fn (c0 Color4, c1 Color4) Color4

// render_composite will create an image image0d on passing corresponding pixels from img_top and img_bot into fn_composite
fn render_composite(img_top Image4, img_bot Image4, offset Point2i, fn_composite Compositor) Image4 {
	// make sure two images are the same size
	mut image := Image4.new(img_bot.size)
	for y in 0 .. img_bot.height() {
		for x in 0 .. img_bot.width() {
			mut c_top := Color4{0, 0, 0, 0}
			if x >= offset.x && y >= offset.y && x - offset.x < img_top.width()
				&& y - offset.y < img_top.height() {
				c_top = img_top.get_xy(x - offset.x, y - offset.y)
			}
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
	return render_composite(Image4.load_png(filename0), Image4.load_png(filename1), Point2i{0, 0},
		composite_color_diff)
}
