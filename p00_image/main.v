module main

import os
import gfx.utils
import gfx.images { Image, Image4 }
import gfx.colors { Color, Color4 }
import gfx.maths

// set to true for extra credit (varies alpha across image)
const over_extra = true

fn main() {
	// Make sure images folder exists, because this is where all
	// generated images will be saved
	if !os.exists(utils.get_output('')) {
		os.mkdir(utils.get_output('')) or { panic(err) }
	}

	println('Rendering images A, B, C...')
	if over_extra {
		println('  B and C have alpha <= 1 (extra credit!)')
	}
	img_a := Image4.render_image0(size)
	img_b := Image4.render_image1(size, over_extra) // set to true for extra credit (varies alpha across image)
	img_c := Image4.render_image2(size, over_extra)

	println('Writing images A, B, C and PNGs...') // write images out just to see them
	img_a.save_png(utils.get_output('image_A.png'))
	img_b.save_png(utils.get_output('image_B.png'))
	img_c.save_png(utils.get_output('image_C.png'))

	println('Testing image A loading and saving as PNG...')
	test_png := Image4.load_png(utils.get_output('image_A.png'))
	test_png.save_png(utils.get_output('image_D.png'))

	println('Testing input/kitty.jpg loading and saving as JPG...')
	test_jpg := Image.load_jpg(utils.get_input('kitty.jpg'))
	test_jpg.save_jpg(utils.get_output('kitty.jpg'))

	println('Rendering checkerboard image...')

	render_checkerboard(Color.tu_purple(), Color.tu_iron(), 8).save_png(utils.get_output('checkerboard.png'))

	println('Rendering gradient images (00)...')
	for num_steps in all_steps {
		render_gradient(Color.tu_purple(), Color.tu_iron(), num_steps).save_png(utils.get_output('00_gradient_${num_steps:03}.png'))
	}

	println('Rendering composite color over images (01)...')
	render_composite(img_a, img_b, maths.Point2i{0, 0}, composite_color_over).save_png(utils.get_output('01_A_over_B.png'))
	render_composite(img_b, img_a, maths.Point2i{0, 0}, composite_color_over).save_png(utils.get_output('01_B_over_A.png'))

	println('Rendering composite color blend images (02)...')
	for blend in blends {
		render_composite(img_a, img_b, maths.Point2i{0, 0}, fn [blend] (c0 Color4, c1 Color4) Color4 {
			return composite_color_blend(c0, c1, blend)
		}).save_png(utils.get_output('02_A_blend${int(100) * blend:03}_B.png'))
	}

	println('Rendering composite color diff images (03)...')

	render_difference(utils.get_output('image_B.png'), utils.get_output('image_C.png')).save_png(utils.get_output('03_B_diff_C.png'))

	render_difference(utils.get_output('image_C.png'), utils.get_output('image_B.png')).save_png(utils.get_output('03_C_diff_B.png'))

	println('Rendering algorithm 0 image (04)...')
	render_algorithm0().save_png(utils.get_output('04_algorithm0.png'))

	println('Rendering algorithm 1 image (05)...')
	algorithm1 := render_algorithm1()
	algorithm1.save_png(utils.get_output('05_algorithm1.png'))

	println('Rendering green screen image (06)...')
	render_green_screen(img_b, colors.Color_u8{255, 25, 25}.as_color(), 0.1).save_png(utils.get_output('06_green_screen_imgA_red.png'))
	render_green_screen(img_b, colors.Color_u8{25, 255, 25}.as_color(), 0.1).save_png(utils.get_output('06_green_screen_imgA_green.png'))

	for key in [0.1, 0.2, 0.3] {
		render_green_screen(algorithm1.as_image4(), colors.Color_u8{12, 44, 138}.as_color(),
			key).save_png(utils.get_output('06_green_screen_algorithm0_' + key.str() + '.png'))
	}

	println('Rendering creative artifact image (07)...')
	kitty := Image4.load_png(utils.get_input('kitty.png'))
	frame := Image4.load_png(utils.get_input('frame.png'))
	gradient_kitty := render_composite(render_gradient(colors.Color_u8{102, 181, 255}.as_color(),
		colors.Color_u8{94, 0, 115}.as_color(), 256).as_image4(), kitty, maths.Point2i{-20, -150},
		fn (c0 Color4, c1 Color4) Color4 {
		return composite_color_blend(c0, c1, 0.6)
	})
	frame_transparent := render_green_screen(frame, colors.Color_u8{255, 255, 255}.as_color(),
		0.2)
	render_composite(frame_transparent, gradient_kitty, maths.Point2i{-5, -6}, composite_color_over).save_png(utils.get_output('07_creative_artifact.png'))

	println('Rendering extra credit (08)')
	render_composite(img_a, img_b, maths.Point2i{-200, -200}, composite_color_over).save_png(utils.get_output('08_extra_credit_negative_offset.png'))
	render_composite(img_a, img_b, maths.Point2i{100, 200}, composite_color_over).save_png(utils.get_output('08_extra_credit_positive_offset.png'))

	println('Done!')
}
