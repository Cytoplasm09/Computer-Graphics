module main

import gfx.maths { Ray }
import gfx.colors { Color }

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
		// compute light visibility (V)
		// compute material response (BRDF)
		// compute cosine falloff (normal dot light direction)
		// accumulate light
	}
	// if material has reflections (lightness of kr > 0, or !kr.is_black())
	if intersection.material.kr.lightness() > 0 {
		// create reflection ray
		// accumulate reflected light (recursive call) scaled by material reflection
	}

	return accum
}
