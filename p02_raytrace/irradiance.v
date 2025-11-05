module main

import gfx.maths { Ray }
import gfx.colors { Color }
import math { clamp, max, sqrt, square }

// max number of interation calls for reflection computation
const reflection_depth = 5

// Computes irradiance (as `Color`) from scene along ray
fn irradiance(ray Ray, scene Scene, depth int, from_n f64) Color {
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
		// if something is blocking the light, subtract its "opacity"
		if shadow_intersect.hit() && shadow_intersect.distance < light_distance - math.epsilon {
			v -= clamp(1 - shadow_intersect.material.kt.lightness(), 0.0, 1.0)
		}

		// compute material response (BRDF)
		brdf := compute_material_brdf(material, v_ray, lr_ray.d, intersection.frame)

		// compute cosine falloff (normal dot light direction)
		cos_falloff := max(0.0, n.dot(lr_ray.d))

		// accumulate light
		accum += (brdf * lr).scale(cos_falloff).scale(v)
	}

	// if material has reflections (lightness of kr > 0, or !kr.is_black())
	mut reflected_color := Color.black()
	if material.kr.lightness() > 0 && depth < reflection_depth {
		// create reflection ray
		kr_d := (ray.d.as_vector() - n.scale(2 * ray.d.dot(n))).as_direction()
		kr_ray := intersection.o().ray_along_direction(kr_d)

		// accumulate reflected light (recursive call) scaled by material reflection
		reflected_color = material.kr * irradiance(kr_ray, scene, depth + 1, from_n)
	}

	// if material is not fully opaque
	if material.kt.lightness() > 0 && depth < reflection_depth {
		// scale accum light by the amount of light that is not refracted
		accum.scale(1 - material.kt.lightness())

		// compute snell's law variables
		to_n := material.n_index
		n_index := from_n / to_n
		c1 := ray.d.negate().dot(n)
		c2 := sqrt(1 - square(n_index) * (1 - square(c1)))
		t := (ray.d.negate().scale(n_index) - n.scale(n_index * c1 + c2)).as_direction()

		kt_ray := intersection.o().ray_along_direction(t)

		// compute reflection/refraction ratio using the Fresnel equations
		cos_theta1 := ray.d.negate().dot(n)
		cos_theta2 := t.negate().dot(n)
		fr_par := square((to_n * cos_theta1 - from_n * cos_theta2) / (to_n * cos_theta1 +
			from_n * cos_theta2))
		fr_per := square((from_n * cos_theta2 - to_n * cos_theta1) / (from_n * cos_theta2 +
			to_n * cos_theta1))
		fr := 0.5 * (fr_par + fr_per)
		ft := 1.0 - fr

		// scale and add refraction and reflection color values to accum
		accum += material.kt * irradiance(kt_ray, scene, depth + 1, to_n).scale(ft) +
			reflected_color.scale(fr)
	} else {
		accum += reflected_color
	}

	return accum
}
