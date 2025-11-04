module main

import gfx.images { Image }
import gfx.maths { Point, Ray }
import gfx.colors { Color }
import math { sqrt }

// Computes image of scene using basic Whitted raytracer.
fn raytrace_image(scene Scene) Image {
	mut image := Image.new(scene.camera.resolution)

	/*
        if no anti-aliasing
            foreach image row (camera.resolution.height)
                foreach pixel in row (camera.resolution.width)
                    compute ray-camera parameters (u,v) for pixel
                    compute camera ray through pixel
                    intersect ray with scene
                    set pixel to color raytraced with ray (`irradiance`)
        else
            // camera.samples is total number of samples to take for each pixel.  see scene.v for details
            foreach image row
                foreach pixel in row
                    init accumulated color
                    foreach sample in y
                        foreach sample in x
                            compute ray-camera parameters (u,v) for pixel sample
                            compute camera ray through pixel sample
                            intersect ray with scene
                            accumulate color raytraced with ray (`irradiance`)
                    set pixel to average of accum color (scale by total number of samples)
        return rendered image
    */
	cam := scene.camera
	res := cam.resolution
	frame := cam.frame
	s := int(sqrt(cam.samples))

	for y in 0 .. res.height {
		for x in 0 .. res.width {
			mut accum := Color.black()

			for sx in 0 .. s {
				for sy in 0 .. s {
					// compute ray-camera parameters (u,v) for pixel sample
					u := f64(x + (f64(sx) + 0.5) / s) / f64(res.width) // [0,1]
					v := 1 - f64(y + (f64(sy) + 0.5) / s) / f64(res.height) // [0,1]
					q := Point{(u - 0.5) * cam.size.width, (v - 0.5) * cam.size.height, -cam.distance}

					// compute camera ray through pixel
					ray := Ray.through_point(frame.o, frame.l2w_point(q))

					// accumulate raytraced color
					if x == 96 && y == 235 {
						accum += irradiance(ray, scene, 0, 1.0, true)
					} else {
						accum += irradiance(ray, scene, 0, 1.0, false)
					}
				}
			}
			// set pixel to average of accum color (scale by total number of samples)
			image.set_xy(x, y, accum.scale(1.0 / f64(cam.samples)))
		}
	}

	return image
}
