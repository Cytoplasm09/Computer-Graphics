module main

import math
import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i }

// Rasterizes a simple star (asterisk) shape
fn raster_star(mut image Image, center Point2i, radius int, num_points int, color Color) {
    cx, cy := center.x, center.y
    for i in 0 .. num_points {
        radians := math.radians(f64(i) * 360.0 / f64(num_points))
        point := Point2i.new( int(0.5 + math.cos(radians) * radius + cx), int(0.5 + math.sin(radians) * radius + cy) )
        raster_line_segment(mut image, center, point, color)
    }
}
