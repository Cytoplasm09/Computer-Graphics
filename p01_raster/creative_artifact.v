module main

import gfx.images { Image }
import gfx.maths { Point2i }
import gfx.colors { Color }

fn render_creative_artifact() Image {
	mut image := Image.new(size)

	// set background
	for x in 0 .. image.width() {
		for y in 0 .. image.height() {
			image.set_xy(x, y, Color.yellow())
		}
	}

	// eyes
	eyes := [Point2i{150, 150}, Point2i{350, 150}]
	for eye_center in eyes {
		// outline
		raster_circle(mut image, eye_center, 70, Color.black())
		// white part
		for eye_radius in 1 .. 70 {
			raster_circle(mut image, Point2i{eye_center.x, eye_center.y}, eye_radius,
				Color.white())
		}
		// pupil
		for eye_radius in 0 .. 30 {
			raster_circle(mut image, Point2i{eye_center.x + 25, eye_center.y + 5}, eye_radius,
				Color.black())
		}
		// color in the center of the pupil
		image.set_xy(eye_center.x + 25, eye_center.y + 5, Color.black())
	}

	// nose
	raster_filled_triangle(mut image, Point2i{256, 225}, Point2i{222, 280}, Point2i{290, 280},
		Color.black(), Color.black())

	// mouth
	ul := Point2i{70, 350}
	bl := Point2i{70, 450}
	ur := Point2i{440, 350}
	br := Point2i{440, 450}
	raster_filled_triangle(mut image, ul, bl, ur, Color.gray(), Color.gray())
	raster_filled_triangle(mut image, bl, br, ur, Color.gray(), Color.gray())

	// teeth

	// horizontal line
	raster_line_segment(mut image, Point2i{70, 400}, Point2i{440, 400})
	num_teeth := 8
	thickness := 5
	// vertical lines
	for tooth in 0 .. num_teeth - 1 {
		x_displace := int((ur.x - ul.x) * f64(tooth + 1) / f64(num_teeth) + ul.x)
		for line in -thickness / 2 .. thickness / 2 {
			raster_line_segment(mut image, Point2i{x_displace + line, ur.y}, Point2i{x_displace +
				line, br.y})
		}
	}

	return image
}
