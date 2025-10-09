module main

import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i }
import math

// raster_filled_triangle Rasterize an arbitrary filled-in triangle triangle
fn raster_filled_triangle(mut image Image, a Point2i, b Point2i, c Point2i, color Color) {
	// handle different order of points
	if c.x < a.x {
		raster_filled_triangle(mut image, c, b, a, color)
		return
	}
	if c.y < b.y {
		raster_filled_triangle(mut image, a, c, b, color)
		return
	}

	// find all the points along each side
	mut a_to_b := find_points(a, b)
	mut b_to_c := find_points(b, c)
	mut a_to_c := find_points(a, c)

	// if triangle is obtuse, add points from a_to_c to  a_to_b
	if a.y < c.y {
		a_to_b << a_to_c
	}

	// go through each point and write rows
	for point in a_to_b {
		mut x := point.x
		y := point.y

		// checks whether point is above or bellow c:
		// if it is above, go until you reach b_to_c
		// if it is bellow, go until you reach a_to_c
		mut end_x := -1
		if point.y < c.y {
			end_x = lookup_point(y, b_to_c).x
		} else {
			end_x = lookup_point(y, a_to_c).x
		}

		// write color until you reach the other opposite of the triangle
		for x < end_x {
			image.set_xy(x, y, color)
			x++
		}
	}
}

// lookup_point Looks through a set of points and returns the one that matches the given y value
// NOTE: returns a point at (-1, -1) if no matching y is found.
fn lookup_point(y int, points []Point2i) Point2i {
	for point in points {
		if point.y == y {
			return point
		}
	}
	return Point2i{-1, -1}
}

fn split_points(points []Point2i, y_split int) ([]Point2i, []Point2i) {
	mut above := []Point2i{}
	mut bellow := []Point2i{}

	for point in points {
		if point.y > y_split {
			bellow << point
		} else {
			above << point
		}
	}

	return above, bellow
}

// same algorithm as raster_line_segment but puts all points in an array rather than writing to an image
fn find_points(p0 Point2i, p1 Point2i) []Point2i {
	mut points := []Point2i{}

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
	return points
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
