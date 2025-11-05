module main

import gfx.images { Image }
import gfx.maths { Point, Point2i, Ray }
import gfx.colors { Color }
import math { floor, sqrt }
import runtime
import x

// Computes image of scene using basic Whitted raytracer.
fn raytrace_image(scene Scene) Image {
	shared image := Image.new(scene.camera.resolution)

	// get the number of available threads (only uses 80% of available threads)
	cpus := int(f64(runtime.nr_cpus()) * 0.90)
	println('num of threads: ' + cpus.str())

	// calculate number of chunks in each dimensions using the factors of the cpu count
	num_x_chunks, num_y_chunks := find_closest_factors(cpus)
	// calculate pixels per chunk
	x_ppc := image.size.width / num_x_chunks
	y_ppc := image.size.height / num_y_chunks

	// spawn threads and render part of image
	mut threads := []thread{}

	// spawn a thread for each chunk
	for x in 0 .. num_x_chunks {
		for y in 0 .. num_y_chunks {
			start := Point2i{x_ppc * x, y_ppc * y}
			end := Point2i{x_ppc * (x + 1), y_ppc * (y + 1)}
			threads << spawn thread_renderer(shared image, scene, start, end)
		}
	}

	// wait until all threads are done
	threads.wait()

	lock image {
		return image.as_image4().as_image()
	}
}

fn thread_renderer(shared finalImage Image, scene Scene, start Point2i, end Point2i) {
	cam := scene.camera
	res := cam.resolution
	frame := cam.frame

	mut image := Image.new(res)

	// number of samples (used for antialiasing)
	s := int(sqrt(cam.samples))

	for y in start.y .. end.y {
		for x in start.x .. end.x {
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

	// lock the final image and copy over the color values
	lock finalImage {
		for y in start.y .. end.y {
			for x in start.x .. end.x {
				finalImage.set_xy(x, y, image.get_xy(x, y))
			}
		}
	}
}

// finds the factors of a number that are the closest to each other
fn find_closest_factors(n int) (int, int) {
	mut a := int(floor(sqrt(n)))
	for a > 1 {
		if n % a == 0 {
			break
		}
		a--
	}
	b := n / a
	return a, b
}
