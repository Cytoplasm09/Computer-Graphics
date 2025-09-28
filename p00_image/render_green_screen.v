module main

import gfx.colors { Color, Color4 }
import gfx.images { Image4 }

// render_composite will create an image based on passing corresponding pixels from img_top and img_bot into fn_composite
fn render_green_screen(input Image4, key Color, tolerance f64) Image4 {
	mut image := Image4.new(input.size)
	for y in 0 .. input.height() {
		for x in 0 .. input.width() {
			c_input := input.get_xy_color(x, y)
			image.set_xy(x, y, composite_green_screen(c_input.as_color4(), key, tolerance))
		}
	}
	return image
}

fn composite_green_screen(color Color4, key Color, tolerance f64) Color4 {
	color_u8 := color.as_color4_u8(1)
	key_u8 := key.as_color4_u8(1)

	if color_u8.r >= key.r - tolerance && color_u8.r <= key.r + tolerance {
		if color_u8.g >= key.g - tolerance && color_u8.g <= key.g + tolerance {
			if color_u8.b >= key.b - tolerance && color_u8.b <= key.b + tolerance {
				return Color4{color.r, color.g, color.b, 0.0}
			}
		}
	}
	return color
}
