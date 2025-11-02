module main

import gfx.maths { Ray }
import gfx.colors { Color }
import math

// max number of interation calls for reflection computation
const reflection_depth = 5

// Computes irradiance (as `Color`) from scene along ray
fn irradiance(ray Ray, scene Scene, depth int) Color {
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
		shadow_intersect := intersect_scene(lr_ray, scene)
		light_distance := intersection.o().distance_to(light.o())
		if shadow_intersect.hit() && shadow_intersect.distance < light_distance {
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
	if material.kr.lightness() > 0 && depth < reflection_depth {
		// create reflection ray
		kr_d := (ray.d.as_vector() - intersection.normal().scale(2 * ray.d.dot(intersection.normal()))).as_direction()
		kr_ray := intersection.o().ray_along_direction(kr_d)

		// accumulate reflected light (recursive call) scaled by material reflection
		accum += material.kr * irradiance(kr_ray, scene, depth + 1)
	}

	// if material is not fully opaque
	if material.o < 1.0 {
		// compute snell's law variables
		n := 1.0 / material.kt
		c1 := intersection.normal().dot(ray.d)
		c2 := math.sqrt(1 - math.square(n) * (1 - math.square(c1)))
		t := (ray.d.negate().scale(n) - intersection.normal().scale(n * c1 + c2)).as_direction()

		kt_ray := intersection.o().ray_along_direction(t)

		accum.scale(material.o)
		accum += irradiance(kt_ray, scene, 0).scale(material.kt)
	}

	return accum
}
