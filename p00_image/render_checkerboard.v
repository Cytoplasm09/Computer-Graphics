module main

import gfx.images { Image }
import gfx.colors { Color }

// renders count-by-count checkerboard image, alternating between even and odd colors
fn render_checkerboard(even Color, odd Color, count int) Image {
	mut image := Image.new(size)

	cell_width := size.width / count
	cell_height := size.height / count

	for y in 0 .. size.height {
		for x in 0 .. size.width {
			col := y / cell_height
			row := x / cell_width
			image.set_xy(x, y, if (row + col) % 2 == 0 { even } else { odd })
		}
	}

	return image
}
