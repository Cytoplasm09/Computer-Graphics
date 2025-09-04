module gfx_geo

import gfx_color
import gfx_maths

// defines a colored vertex
pub struct Vertex2i {
pub:
    point gfx_maths.Point2i @[required]
    color gfx_color.Color
}

// defines a colored line segment between two `Point2i`s
pub struct LineSegment2i {
pub:
    p0    gfx_maths.Point2i
    p1    gfx_maths.Point2i
    color gfx_color.Color
}
