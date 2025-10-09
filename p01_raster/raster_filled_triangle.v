module main

import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i }
import math

// raster_filled_triangle Rasterize a filled an arbitrary filled-in triangle triangle
fn raster_filled_triangle(mut image Image, a Point2i, b Point2i, c Point2i, color Color) {
	a_to_b := b - a
	b_to_c := c - b
	c_to_a := a - c
	mut a_to_b_points := []Point2i{}
	mut b_to_c_points := []Point2i{}
	find_points(mut a_to_b_points, a, b)
	find_points(mut b_to_c_points, b, c)

	for point in a_to_b_points {
		x := point.x
		mut y := point.y
		for past() {
			y++
			image.set_xy(x, y)
		}
	}
}

fn find_points(mut points []Point2i, p0 Point2i, p1 Point2i) {
	x0 := p0.x
	y0 := p0.y

	x1 := p1.x
	y1 := p1.y

	if x1 > x0 { // Right Side
		if y1 > y0 {
			find_points_bottom(mut points, x0, y0, x1, y1)
		}
		// Quadrant IV
		else {
			find_points_top(mut points, x0, y0, x1, y1)
		} // Quadrant I
	} else { // Left Side
		if y1 > y0 {
			find_points_top(mut points, x1, y1, x0, y0)
		}
		// Quadrant III
		else {
			find_points_bottom(mut points, x1, y1, x0, y0)
		} // Quadrant II
	}
}

fn find_points_bottom(mut point []Point2i, x0 int, y0 int, x1 int, y1 int) {
	dx := x1 - x0
	dy := y1 - y0

	// Check if making line vertically or horizontally
	if dx > dy {
		mut d := 2 * dy - dx
		mut y := y0

		for x in x0 .. x1 + 1 {
			point << Point2i{x, y}
			if d > 0 {
				y += 1
				d = d - 2 * dx
			}
			d = d + 2 * dy
		}
	} else {
		mut d := 2 * dx - dy
		mut x := x0

		for y in y0 .. y1 + 1 {
			point << Point2i{x, y}
			if d > 0 {
				x += 1
				d = d - 2 * dy
			}
			d = d + 2 * dx
		}
	}
}

fn find_points_top(mut point []Point2i, x0 int, y0 int, x1 int, y1 int) {
	dx := x1 - x0
	dy := -(y1 - y0)

	if dx > math.abs(dy) {
		mut d := 2 * dy - dx
		mut y := y0

		for x in x0 .. x1 + 1 {
			point << Point2i{x, y}
			if d < 0 {
				y -= 1
				d = d + 2 * dx
			}
			d = d - 2 * dy
		}
	} else {
		mut d := 2 * dx - dy
		mut x := x0

		// decrement y negatively
		for y := y0; y > y1 - 1; y -= 1 {
			point << Point2i{x, y}
			if d < 0 {
				x += 1
				d = d + 2 * dy
			}
			d = d - 2 * dx
		}
	}
}
