module main

import gfx.colors { Color4 }

// color_over computes color of c_top over c_bottom
fn composite_color_over(c_top Color4, c_bottom Color4) Color4 {
	mut c := Color4{0, 0, 0, 0}

	/*
        compute color of c_top OVER c_bottom
    */
	c.a = c_top.a + (1 - c_top.a) * c_bottom.a

	if c.a == 0 {
		return c
	}

	c.r = (c_top.a * c_top.r + (1 - c_top.a) * c_bottom.a * c_bottom.r) / c.a
	c.g = (c_top.a * c_top.g + (1 - c_top.a) * c_bottom.a * c_bottom.g) / c.a
	c.b = (c_top.a * c_top.b + (1 - c_top.a) * c_bottom.a * c_bottom.b) / c.a

	return c
}
