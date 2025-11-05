module main

import gfx.images { Image }
import gfx.maths { Point, Ray }
import gfx.colors { Color }
import math { sqrt }
import runtime
import time

// Computes image of scene using basic Whitted raytracer.
fn raytrace_image(scene Scene) Image {
	shared image := Image.new(scene.camera.resolution)

	// get the number of available threads (only uses 80% of available threads)
	cpus := int(f64(runtime.nr_cpus()) * 0.80)

	// spawn threads and render part of image
	mut threads := []thread{}

	elapsed_time := time.new_stopwatch()

	for i in 0 .. cpus {
		threads << spawn thread_renderer(shared image, scene, i, cpus)
	}

	// wait until all threads are done
	threads.wait()

	lock image {
		println('elapsed time: ' + elapsed_time.elapsed().str())
		return image.as_image4().as_image()
	}
}

fn thread_renderer(shared finalImage Image, scene Scene, threadNum int, numThread int) {
	cam := scene.camera
	res := cam.resolution
	frame := cam.frame

	mut image := Image.new(res)

	// number of samples (used for antialiasing)
	s := int(sqrt(cam.samples))

	for y in 0 .. res.height {
		for x in 0 .. res.width {
			// only raytrace this thread's pixels
			if (x + y) % numThread != threadNum {
				continue
			}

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
					accum += irradiance(ray, scene, 0, 1.0)
				}
			}
			// set pixel to average of accum color (scale by total number of samples)
			image.set_xy(x, y, accum.scale(1.0 / f64(cam.samples)))
		}
	}

	for y in 0 .. image.height() {
		for x in 0 .. image.width() {
			// only copy over this thread's pixels
			if (x + y) % numThread != threadNum {
				continue
			}

			// lock the final image and copy over the color value
			lock finalImage {
				finalImage.set_xy(x, y, image.get_xy(x, y))
			}
		}
	}
}
