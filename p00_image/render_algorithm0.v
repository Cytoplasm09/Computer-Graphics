module main

import gfx.maths { Point2i }
import gfx.images { Image }
import gfx.colors { Color }
import gfx.geo { Vertex2i }

// render_algorithm renders an image following a simple algorithm
fn render_algorithm0() Image {
    mut image := Image.new(size)

    // pick three random locations and colors
    min := Point2i{0, 0}
    max := Point2i{size.width, size.height}
    corners := [
        Vertex2i{ Point2i.rand(min, max), Color.red() },
        Vertex2i{ Point2i.rand(min, max), Color.green() },
        Vertex2i{ Point2i.rand(min, max), Color.blue() },
    ]
    mut point := Point2i.rand(min, max)
    mut color := Color.white()

    /*
        repeat iterations
            write color into image at position
            choose one of the corners at random
            update position by moving it halfway to corner position
            update color by moving it halfway to corner color

        once you have a working implementation, update the const iterations (see top of this file)
    */

    return image
}