module main

import gfx.colors { Color4 }

// color_blend computes color of blending c0 into c1 by factor.
fn composite_color_blend(c0 Color4, c1 Color4, factor f64) Color4 {
    mut c := Color4{ 0, 0, 0, 0 }

    /*
        compute color of blending c0 and c1 by factor.
        - when factor == 0.0, final color is c0
        - when factor == 0.5, final color is average of c0 and c1
        - when factor == 1.0, final color is c1
    */

    return c
}
