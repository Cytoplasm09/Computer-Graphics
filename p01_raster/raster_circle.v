module main

import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i }

// Rasterize the perimeter of a circle using Midpoint Circle Algorithm
fn raster_circle(mut image Image, center Point2i, radius int, color Color) {
	/*
        Implement Midpoint Circle Algorithm found on Wikipedia
        https://en.wikipedia.org/wiki/Midpoint_circle_algorithm
        https://gfx.cse.taylor.edu/courses/cos350/slides/31_ImageFormation_Rasterization.md.html?scale#sect016
    */

	x0 := center.x
	y0 := center.y

	// starting point
	mut x := radius
	mut y := 0

	mut dx := 1
	mut dy := 1
	mut err := dx - 2 * radius

	for x >= y {
		image.set_xy(x0 + x, y0 + y, color) // octant 1
		image.set_xy(x0 + y, y0 + x, color) // octant 2
		image.set_xy(x0 - y, y0 + x, color) // octant 3
		image.set_xy(x0 - x, y0 + y, color) // octant 4
		image.set_xy(x0 - x, y0 - y, color) // octant 5
		image.set_xy(x0 - y, y0 - x, color) // octant 6
		image.set_xy(x0 + y, y0 - x, color) // octant 7
		image.set_xy(x0 + x, y0 - y, color) // octant 8

		if err <= 0 {
			y += 1
			err += dy
			dy += 2
		} else {
			x -= 1
			dx += 2
			err += -2 * radius + dx
		}
	}
}
