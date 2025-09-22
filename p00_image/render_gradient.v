module main

import math
import gfx.images { Image }
import gfx.colors { Color }

// renders a stepped, vertical color gradient
fn render_gradient(top Color, bottom Color, num_steps int) Image {
	mut image := Image.new(size)

	/*
        foreach row in 0 .. size.height
            foreach col in 0 .. size.width
                set pixel color in image such that:
                - top row is `top`
                - bottom row is `bottom`
                - rows between have `num_steps` evenly spaced colors

        note: you will need to cast ints to f64, otherwise division will be integer division,
              and you will get incorrect answers.  for example
              1 / 2 = 0
                but
              f64(1) / f64(2) = 1.0 / 2.0 = 0.5
    */
	step_height := f64(size.height) / f64(num_steps)

	for row in 0 .. size.height {
		factor := int(f64(row) / f64(step_height)) / f64(num_steps)
		blend := composite_color_blend(top.as_color4(), bottom.as_color4(), factor)

		for col in 0 .. size.width {
			image.set_xy(col, row, blend.as_color())
		}
	}

	return image
}
