module main

import math
import gfx.maths { Point2i }
import gfx.images { Image }
import gfx.colors { Color }
import gfx.geo { LineSegment2i }

// Rasterize a _simple_ horizontal line segment
fn raster_horizontal_line_segment(mut image Image, p0 Point2i, p1 Point2i, color Color) {
	assert p0.y == p1.y

	// set pixel colors in image along horizontal line between p0 and p1
	y := p0.y
	x_min := math.min(p0.x, p1.x)
	x_max := math.max(p0.x, p1.x)
	for x in x_min .. (x_max + 1) {
		image.set_xy(x, y, color)
	}
}

// Rasterize a _simple_ vertical line segment
fn raster_vertical_line_segment(mut image Image, p0 Point2i, p1 Point2i, color Color) {
	assert p0.x == p1.x

	// set pixel colors in image along vertical line between p0 and p1
	x := p0.x
	y_min := math.min(p0.y, p1.y)
	y_max := math.max(p0.y, p1.y)
	for y in y_min .. (y_max + 1) {
		image.set_xy(x, y, color)
	}
}

// Rasterize a _simple_ line segment, which must either have coincident endpoints, be horizontal, or be vertical
fn raster_simple_line_segment(mut image Image, p0 Point2i, p1 Point2i, color Color) {
	assert p0.x == p1.x || p0.y == p1.y
	if p0.y == p1.y {
		raster_horizontal_line_segment(mut image, p0, p1, color)
	}
	// horizontal line segment
	else {
		raster_vertical_line_segment(mut image, p0, p1, color)
	} // vertical line segment
}

// Rasterizes an arbitrary line segment (general form of raster_simple_line_segment)
fn raster_line_segment(mut image Image, p0 Point2i, p1 Point2i, color ...Color) {
	/*
        Implement Bresenham's Line Algorithm
        https://en.wikipedia.org/wiki/Bresenham%27s_line_algorithm#Algorithm
        https://gfx.cse.taylor.edu/courses/cos350/slides/31_ImageFormation_Rasterization.md.html?scale#sect005

        Suggestion: implement the integer arithmetic algorithm

        Note: Pseudocode below is modified version of Wikipedia's listing,
              but it only handles case where x0 <= x1, y0 <= y1, and dy <= dx!
        --->  You will need to generalize it to handle other conditions.  <----

        dx = x1 - x0
        dy = y1 - y0
        D = 2*dy - dx
        y = y0
        foreach x in [x0, x1]
            write color into image at (x, y)
            if D > 0
                y = y + 1
                D = D - 2*dx
            D = D + 2*dy
    */

	x0 := p0.x
	y0 := p0.y

	x1 := p1.x
	y1 := p1.y

	mut c0 := Color{}
	mut c1 := Color{}
	// handle linear interpolation
	if color.len > 1 {
		c0 = color[0]
		c1 = color[1]
	} else if color.len == 1 {
		c0 = color[0]
		c1 = color[0]
	} else {
		panic('must specify at least one color for line segment rasterization')
	}

	if x1 > x0 { // Right Side
		if y1 > y0 {
			raster_line_segment_bottom(mut image, x0, y0, x1, y1, c0, c1)
		}
		// Quadrant IV
		else {
			raster_line_segment_top(mut image, x0, y0, x1, y1, c0, c1)
		} // Quadrant I
	} else { // Left Side
		if y1 > y0 {
			raster_line_segment_top(mut image, x1, y1, x0, y0, c1, c0)
		}
		// Quadrant III
		else {
			raster_line_segment_bottom(mut image, x1, y1, x0, y0, c1, c0)
		} // Quadrant II
	}
}

fn raster_line_segment_bottom(mut image Image, x0 int, y0 int, x1 int, y1 int, c0 Color, c1 Color) {
	dx := x1 - x0
	dy := y1 - y0

	// Check if making line vertically or horizontally
	if dx > dy {
		mut d := 2 * dy - dx
		mut y := y0

		for x in x0 .. x1 + 1 {
			image.set_xy(x, y, c0.lerp(c1, f64((x - x0)) / f64(dx)))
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
			image.set_xy(x, y, c0.lerp(c1, f64((y - y0)) / f64(dy)))
			if d > 0 {
				x += 1
				d = d - 2 * dy
			}
			d = d + 2 * dx
		}
	}
}

fn raster_line_segment_top(mut image Image, x0 int, y0 int, x1 int, y1 int, c0 Color, c1 Color) {
	dx := x1 - x0
	dy := -(y1 - y0)

	if dx > math.abs(dy) {
		mut d := 2 * dy - dx
		mut y := y0

		for x in x0 .. x1 + 1 {
			image.set_xy(x, y, c0.lerp(c1, f64((x - x0)) / f64(dx)))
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
			image.set_xy(x, y, c0.lerp(c1, f64((y - y0)) / f64(-dy)))
			if d < 0 {
				x += 1
				d = d + 2 * dy
			}
			d = d - 2 * dx
		}
	}
}

// Rasterizes a list of line segments
fn raster_line_segments(mut image Image, collinesegs []LineSegment2i) {
	for collineseg in collinesegs {
		raster_line_segment(mut image, collineseg.p0, collineseg.p1, collineseg.color,
			collineseg.color)
	}
}
