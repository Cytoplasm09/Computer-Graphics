module main

import gfx.colors { Color }
import gfx.maths { Ray }

// Compute direct lighting response (as Color) and ray from point of intersection to light.
// NOTE: assume no shadow intersections
fn compute_direct_light_response_ray(light Light, hit Intersection) (Color, Ray) {
	/*
        compute light response as kl scaled by 1 over squared distance between intersection and light
        compute light ray from intersection to light
        return both (see https://docs.vlang.io/functions.html#returning-multiple-values)
    */

	// compute light response as kl scaled by 1 over squared distance between intersection and light
	lr := light.kl.scale(1 / light.o().distance_squared_to(hit.o()))

	// compute light ray from intersection to light
	ray := hit.o().ray_to(light.o())

	return lr, ray
}
