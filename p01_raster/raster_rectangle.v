module main

import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2i, Size2i }

// Rasterizes a rectangle
fn raster_rectangle(mut image Image, center Point2i, size Size2i, color Color) {
    top_left     := Point2i{ center.x - size.width, center.y - size.height }
    bottom_left  := Point2i{ center.x - size.width, center.y + size.height }
    bottom_right := Point2i{ center.x + size.width, center.y + size.height }
    top_right    := Point2i{ center.x + size.width, center.y - size.height }

    // NOTE: can replace raster_simple_line_segment with raster_line_segment once implemented
    raster_simple_line_segment(mut image, top_left,     bottom_left,  color)  // left side
    raster_simple_line_segment(mut image, bottom_left,  bottom_right, color)  // bottom side
    raster_simple_line_segment(mut image, bottom_right, top_right,    color)  // right side
    raster_simple_line_segment(mut image, top_right,    top_left,     color)  // top side
}
