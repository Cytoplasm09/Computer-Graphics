module main

import os
import math
import gfx.utils
import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point2, Point2i, Size2i }

fn main() {
	// Make sure images folder exists, because this is where all
	// generated images will be saved
	if !os.exists(utils.get_output('')) {
		os.mkdir(utils.get_output('')) or { panic(err) }
	}

	println('Rendering rectangle...')

	render_image([
		fn (mut image Image) {
			raster_rectangle(mut image, center, Size2i{radius, radius * 3 / 4}, Color.white())
		},
	]).save_png(utils.get_output('00_rectangle.png'))

	println('Rendering star...')

	render_image([
		fn (mut image Image) {
			raster_star(mut image, center, radius, num_points, Color.yellow())
		},
	]).save_png(utils.get_output('01_star.png'))

	println('Rendering fixed polygon...')

	render_image([
		fn (mut image Image) {
			raster_fixed_polygon(mut image, center, radius, Color.cyan())
		},
	]).save_png(utils.get_output('02_fixed_polygon.png'))

	println('Rendering regular polygon...')

	render_image([
		fn (mut image Image) {
			raster_regular_polygon(mut image, center, radius, num_sides, Color.red())
		},
	]).save_png(utils.get_output('03_regular_polygon.png'))

	println('Rendering circle...')

	render_image([
		fn (mut image Image) {
			raster_circle(mut image, center, radius, Color.green())
		},
	]).save_png(utils.get_output('04_circle.png'))

	println('Rendering circles...')
	// NOTE: you can "stack" up rasterizer functions to render a more interesting `Image`

	render_image([
		fn (mut image Image) {
			raster_circle(mut image, center, radius_sm, Color.red())
		},
		fn (mut image Image) {
			raster_circle(mut image, center, radius_md, Color.green())
		},
		fn (mut image Image) {
			raster_circle(mut image, center, radius, Color.blue())
		},
	]).save_png(utils.get_output('04_circles.png'))

	println('Rendering fractal tree...')
	shape_fractal_tree := generate_fractal_tree(Point2.new(256, 500), // start
	 100, // length
	 math.radians(270), // direction
	 0.75, // length_factor
	 math.radians(30), // spread
	 0.85, // spread_factor
	 10 // max_count
	 )

	render_image([
		fn [shape_fractal_tree] (mut image Image) {
			raster_line_segments(mut image, shape_fractal_tree)
		},
	]).save_png(utils.get_output('05_fractal_tree.png'))

	println('Rendering line segments from file...')
	raster_from_file(utils.get_input('vector_graphic_file.txt'), Color.red()).save_png(utils.get_output('06_raster_from_file.png'))

	println('Rendering filled in triangle...')

	render_image([
		fn (mut image Image) {
			raster_filled_triangle(mut image, Point2i{50, 150}, Point2i{50, 50}, Point2i{150, 149},
				Color.red(), Color.yellow())
		},
		fn (mut image Image) {
			raster_filled_triangle(mut image, Point2i{350, 50}, Point2i{250, 150}, Point2i{400, 125},
				Color.green(), Color.blue())
		},
		fn (mut image Image) {
			raster_filled_triangle(mut image, Point2i{50, 350}, Point2i{20, 200}, Point2i{150, 450},
				Color.magenta(), Color.cyan())
		},
	]).save_png(utils.get_output('07_raster_filled_triangles.png'))

	println('Rendering creative artifact...')
	render_creative_artifact().save_png(utils.get_output('08_creative_artifact.png'))

	println('Done!')
}
