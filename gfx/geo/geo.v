module geo

import colors { Color }
import maths { Point2i, Point2, Vector2 }


// defines a colored vertex
pub struct Vertex2i {
pub:
    point Point2i @[required]
    color Color
}

// defines a colored line segment between two `Point2i`s
pub struct LineSegment2i {
pub:
    p0    Point2i
    p1    Point2i
    color Color
}


// used to offset int coords to be at pixel center
const offset_pixel_center = Vector2.new(0.5, 0.5)


/***************************************
 * constructors and constants
 **************************************/

// constructor for `Vertex2i`
pub fn Vertex2i.new(point Point2i, color Color) Vertex2i {
    return Vertex2i{ point, color }
}

// constructor for `LineSegment2i`
pub fn LineSegment2i.new(p0 Point2i, p1 Point2i, color Color) LineSegment2i {
    return LineSegment2i{ p0, p1, color }
}

// constructor for `LineSegment2i` using `Point2` (assuming integer coordinates at pixel center)
pub fn LineSegment2i.new_from_point2(p0 Point2, p1 Point2, color Color) LineSegment2i {
    return LineSegment2i{ p0.add(offset_pixel_center).as_point2i(), p1.add(offset_pixel_center).as_point2i(), color }
}

