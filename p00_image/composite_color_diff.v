module main

import gfx.colors { Color4 }

// color_diff exaggerates the difference between c0 and c1
fn composite_color_diff(c0 Color4, c1 Color4) Color4 {
	blend_factor := 0.05

	/*
        indicate whether there is a difference between c0 and c1.
        if c0 and c1 are the same color, return white; otherwise, return red.
        in order to see a bit more context in the diff image, rather than returning
        only white/red, consider blending between white/red and the c0 with a factor
        of 0.05.

        Note: each channel of c0 may differ from c1 by an amount that is smaller
              than what will be matter when the PNG image is written, because
              the float values in [0, 1] are converted to int values in [0, 255].
              So, first convert each color channel to u8 using as_color4_u8,
              then compare the u8 values.
    */
	c0_u8 := c0.as_color4_u8(1)
	c1_u8 := c1.as_color4_u8(1)

	if c0_u8.r != c1_u8.r {
		return composite_color_blend(Color4{255, 0, 0, 1.0}, c0, blend_factor)
	}
	if c0_u8.g != c1_u8.g {
		return composite_color_blend(Color4{255, 0, 0, 1.0}, c0, blend_factor)
	}
	if c0_u8.b != c1_u8.b {
		return composite_color_blend(Color4{255, 0, 0, 1.0}, c0, blend_factor)
	}
	if c0_u8.a != c1_u8.a {
		return composite_color_blend(Color4{255, 0, 0, 1.0}, c0, blend_factor)
	}

	return composite_color_blend(Color4{255, 255, 255, 1.0}, c0, blend_factor)
}
