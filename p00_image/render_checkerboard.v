module main

import gfx.images { Image }
import gfx.colors { Color }

// renders count-by-count checkerboard image, alternating between even and odd colors
fn render_checkerboard(even Color, odd Color, count int) Image {
	mut image := Image.new(size)

	/*
        compute cell width and height as size.width/count and size.height/count, respectively
        foreach y in 0 .. size.height
            foreach x in 0 .. size.width
                use y, x, cell width, and cell height to determine row and col
                set pixel color in image such that:
                - if row + col is even, use even color
                - if row + col is odd, use odd color
    */

	cell_width := size.width / count
	cell_height := size.height / count

	for y in 0 .. size.height {
		for x in 0 .. size.width {
			col := y / cell_height
			row := x / cell_width
			if (row + col) % 2 == 0 {
				image.set_xy(x, y, even)
			} else {
				image.set_xy(x, y, odd)
			}
		}
	}

	return image
}
