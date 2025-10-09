module main

import gfx.utils { Loader }
import gfx.images { Image }
import gfx.maths { Point2i, Size2i }
import gfx.colors { Color }

fn raster_from_file(filename string, color ...Color) Image {
	mut stream := Loader.load(filename)
	// get the height and width for the image
	width := read_int(mut stream)
	height := read_int(mut stream)

	// get the number of segments
	num_segments := read_int(mut stream)

	// create blank image
	mut image := Image.new(Size2i{width, height})

	// add each segment to the array
	for _ in 0 .. num_segments {
		p0 := Point2i{read_int(mut stream), read_int(mut stream)}
		p1 := Point2i{read_int(mut stream), read_int(mut stream)}

		// raster line segment onto image
		raster_line_segment(mut image, p0, p1, ...color)
	}

	return image
}

fn read_int(mut stream Loader) int {
	stream.eat_whitespace()
	return stream.get_int_ascii()
}
