module main

import gfx.maths { Point2i }
import gfx.images { Image }
import gfx.colors { Color }
import gfx.geo { Vertex2i }

pub const iterations = 10000000

// render_algorithm renders an image following a simple algorithm
fn render_algorithm0() Image {
	/*
        repeat iterations
            write color into image at position
            choose one of the corners at random
            update position by moving it halfway to corner position
            update color by moving it halfway to corner color

        once you have a working implementation, update the const iterations (see top of this file)
    */

	mut image := Image.new(size)

	// pick three random locations and colors
	min := Point2i{0, 0}
	max := Point2i{size.width, size.height}
	corners := [
		Vertex2i{Point2i.rand(min, max), Color.red()},
		Vertex2i{Point2i.rand(min, max), Color.green()},
		Vertex2i{Point2i.rand(min, max), Color.blue()},
	]
	mut point := Point2i.rand(min, max)
	mut color := Color.new(0, 0, 0)

	for i in 0 .. iterations {
		image.set_xy(point.x, point.y, color)
		corner := corners[maths.rand_int_in_range(0, 3)]
		point = midpoint(point, corner.point)
		color = composite_color_blend(color.as_color4(), corner.color.as_color4(), 0.5).as_color()
	}

	return image
}

fn midpoint(p0 Point2i, p1 Point2i) Point2i {
	x := (p0.x + p1.x) / 2
	y := (p0.y + p1.y) / 2

	return Point2i{x, y}
}
