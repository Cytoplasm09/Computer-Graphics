module geo

import colors
import maths

// defines a colored vertex
pub struct Vertex2i {
pub:
    point maths.Point2i @[required]
    color colors.Color
}

// defines a colored line segment between two `Point2i`s
pub struct LineSegment2i {
pub:
    p0    maths.Point2i
    p1    maths.Point2i
    color colors.Color
}
