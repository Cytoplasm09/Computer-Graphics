module main

import gfx.maths { Ray }
import gfx.colors { Color }
import v2.gen.v

// Computes irradiance (as `Color`) from scene along ray
fn irradiance(ray Ray, scene Scene) Color {
	mut accum := Color.black()

	/*
        get scene intersection
        if not hit, return scene's background light intensity
        accumulate color starting with ambient term
        foreach light
            compute light response (L) and light ray (hit.o --> light)
                (see https://docs.vlang.io/functions.html#returning-multiple-values)
            compute light visibility (V)
            compute material response (BRDF)
            compute cosine falloff (normal dot light direction)
            accumulate light
        if material has reflections (lightness of kr > 0, or !kr.is_black())
            create reflection ray
            accumulate reflected light (recursive call) scaled by material reflection
        return accumulated color
    */

	// intersect ray with scene
	intersection := intersect_scene(ray, scene)

	// if not hit, return scene's background light intensity
	if intersection == no_intersection {
		return scene.background_light
	}

	// accumulate color starting with ambient term
	for light in scene.lights {
		// compute light response (L) and light ray (hit.o --> light)
		lr, lr_ray := compute_direct_light_response_ray(light, intersection)

		// compute light visibility (V)
		lv := maths.Direction{
			x: 0.0
			y: 0.0
			z: 0.0
		}

		// compute material response (BRDF)
		brdf := compute_material_brdf(intersection.material, lv, lr_ray.d, intersection.frame)

		// compute cosine falloff (normal dot light direction)
		cos_falloff := intersection.normal().dot(lr_ray.d)

		// accumulate light
		accum = lr.scale(cos_falloff) + brdf
	}
	// if material has reflections (lightness of kr > 0, or !kr.is_black())
	if intersection.material.kr.lightness() > 0 {
		// create reflection ray
		// accumulate reflected light (recursive call) scaled by material reflection
	}

	return accum
}
