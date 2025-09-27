module main

import math.complex { Complex }
import gfx.colors
import gfx.images { Image }

fn render_algorithm1() Image {
	mut image := Image.new(size)
	w, h := image.width(), image.height()
	max_iterations := colors.ramp.len() * 10

	// example of creating complex number 1+2i:
	//     c := complex.Complex{ 1, 2 }

	/*
        foreach location (x,y) in image
            initialize z to the complex number: (        0        ) + (        0        )i
            set c to the complex number:        ( 2 * x / w - 1.5 ) + ( 2 * y / h - 1.0 )i
                                                \______ real _____/   \___ imaginary ___/
            loop a maximum of max_iterations times (use i to keep track of current iteration)
                update z to z * z + c
                if z starts heading toward infinity (`z.abs() > 2`) then
                    write colors.ramp.color(i) into image at (x,y)
                    break out of iteration loop

        notes:
        - z will be updated, so it must be declared `mut`
        - use `complex.Complex{ real, imaginary }` to create complex numbers
        - cast x and y to f64 when computing components of c
    */
	for x in 0 .. image.width() {
		for y in 0 .. image.height() {
			mut z := Complex{0.0, 0.0}
			c := Complex{(2 * f64(x) / w - 1.5), (2 * f64(y) / h - 1.0)}

			for i in 0 .. max_iterations {
				z = z * z + c
				if z.abs() > 2 {
					image.set_xy(x, y, colors.ramp.color(i))
					break
				}
			}
		}
	}

	return image
}
