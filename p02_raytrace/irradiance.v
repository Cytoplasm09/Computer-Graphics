module main

import gfx.maths { Ray }
import gfx.colors { Color }
import math

// max number of interation calls for reflection computation
const reflection_depth = 5

// Computes irradiance (as `Color`) from scene along ray
fn irradiance(ray Ray, scene Scene, depth int, debug bool) Color {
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
	n := intersection.normal()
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
		v_ray := intersection.o().direction_to(ray.e)

		// compute light visibility (V)
		mut v := 1.0
		// check to see if light has clear line of sight (this creates shadows)
		shadow_intersect := intersect_scene(lr_ray, scene)
		light_distance := intersection.o().distance_to(light.o())
		if shadow_intersect.hit() && shadow_intersect.distance < light_distance {
			v -= shadow_intersect.material.o
		}

		// compute material response (BRDF)
		brdf := compute_material_brdf(material, v_ray, lr_ray.d, intersection.frame)

		// compute cosine falloff (normal dot light direction)
		cos_falloff := math.max(0.0, n.dot(lr_ray.d))

		// accumulate light
		accum += (brdf * lr).scale(cos_falloff).scale(v)
	}

	// if material has reflections (lightness of kr > 0, or !kr.is_black())
	if material.kr.lightness() > 0 && depth < reflection_depth {
		// create reflection ray
		kr_d := (ray.d.as_vector() - n.scale(2 * ray.d.dot(n))).as_direction()
		kr_ray := intersection.o().ray_along_direction(kr_d)

		// accumulate reflected light (recursive call) scaled by material reflection
		accum += material.kr * irradiance(kr_ray, scene, depth + 1, false)
	}

	// if material is not fully opaque
	if material.o < 1.0 {
		// compute snell's law variables
		n_index := 1.0 / material.kt
		c1 := ray.d.dot(n)
		c2 := math.sqrt(1 - math.square(n_index) * (1 - math.square(c1)))
		t := (ray.d.scale(n_index) + n.scale(n_index * c1 + c2)).as_direction()
		// t := ray.d

		if debug {
			println('n:  ' + n.str())
			println('c1: ' + c1.str())
			println('c2: ' + c2.str())
			println('t:  ' + t.str())
		}

		kt_ray := intersection.o().ray_along_direction(t)

		accum.scale(material.o)
		accum += irradiance(kt_ray, scene, 0, false).scale(material.kt)
	}

	return accum
}
