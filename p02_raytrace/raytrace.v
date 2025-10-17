module main

import math
import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point, Ray }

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
	res := scene.camera.resolution

	for y in 0 .. res.height {
		for x in 0 .. res.width {
			// compute ray-camera parameters (u,v) for pixel sample
			u := f64((x + 0.5)) / f64(res.width) // [0,1]
			v := 1 - f64((y + 0.5)) / f64(res.height) // [0,1]
			q := Point{res.width * (u - 0.5), res.height * (v - 0.5), -scene.camera.distance}

			// compute camera ray through pixel
			ray := Ray.through_point(scene.camera.frame.o, q)

			// intersect ray with scene
			intersection := intersect_scene(ray, scene)

			// accumulate color raytraced with ray
			if intersection == no_intersection {
				image.set_xy(x, y, Color.black())
			} else {
				image.set_xy(x, y, Color.white().lerp(Color.blue(), math.clamp(intersection.distance,
					0, 1)))
			}
		}
	}

	return image
}
