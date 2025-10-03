module main

import math
import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i }

// Rasterizes a simple, fixed, closed polygon (rotated square)
fn raster_fixed_polygon(mut image Image, center Point2i, radius int, color Color) {
	cx, cy := center.x, center.y
	cr, sr := int(0.5 + 0.5403023059 * f64(radius)), int(0.5 + 0.8414709848 * f64(radius))
	points := [
		Point2i{cx + cr, cy + sr},
		Point2i{cx - sr, cy + cr},
		Point2i{cx - cr, cy - sr},
		Point2i{cx + sr, cy - cr},
	]
	raster_line_segment(mut image, points[0], points[1], color)
	raster_line_segment(mut image, points[1], points[2], color)
	raster_line_segment(mut image, points[2], points[3], color)
	raster_line_segment(mut image, points[3], points[0], color)
}

// Rasterize the perimeter of a regular closed polygon
fn raster_regular_polygon(mut image Image, center Point2i, radius int, num_sides int, color Color) {
	/*
        for each side
            compute corner points for each side (tip: use math.cos, math.sin, math.pi)
            rasterize that side as line segment
    */
	angle_diff := 360 / num_sides

	mut p0 := Point2i{0, 0}
	mut p1 := Point2i{0, 0}

	for angle := 0; angle <= 360; angle += angle_diff {
		println(angle)

		p0 = Point2i{center.x + int(radius * math.cos(angle)), center.y +
			int(radius * math.sin(angle))}
		p1 = Point2i{center.x + int(radius * math.cos(angle + angle_diff)), center.y +
			int(radius * math.sin(angle + angle_diff))}

		raster_line_segment(mut image, p0, p1, color)
	}
}
