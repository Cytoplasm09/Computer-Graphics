module main

import gfx.maths { Ray }
import gfx.colors { Color }
import math

// Computes irradiance (as `Color`) from scene along ray
fn irradiance(ray Ray, scene Scene) Color {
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
	material := intersection.material

	// if not hit, return scene's background light intensity
	if intersection.miss() {
		return scene.background_light
	}

	// accumulate color starting with ambient term
	mut accum := scene.ambient_light * material.kd

	for light in scene.lights {
		// compute light response (L) and light ray (hit.o --> light)
		mut lr, lr_ray := compute_direct_light_response_ray(light, intersection)

		// check to see if light has clear line of sight (this creates shadows)
		if intersect_scene(lr_ray, scene).hit() {
			continue
		}

		// compute light visibility (V)
		lv := intersection.o().direction_to(ray.e)

		// compute material response (BRDF)
		brdf := compute_material_brdf(material, lv, lr_ray.d, intersection.frame)

		// compute cosine falloff (normal dot light direction)
		cos_falloff := math.max(0.0, intersection.normal().dot(lr_ray.d))

		// accumulate light
		accum += (brdf * lr).scale(cos_falloff)
	}

	// if material has reflections (lightness of kr > 0, or !kr.is_black())
	if material.kr.lightness() > 0 {
		// create reflection ray
		reflection_ray := intersection.o().ray_along_direction(ray.d.reflect(intersection.normal()))

		// accumulate reflected light (recursive call) scaled by material reflection
		accum += material.kr * irradiance(reflection_ray, scene)
		// accum += material.kt * raytrace(intersection.o(), reflection_ray)
	}

	return accum
}
