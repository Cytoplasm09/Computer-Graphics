module main

import math
import gfx.maths { Frame, Ray }

// Determines if given ray intersects given sphere.
fn intersect_sphere(ray Ray, sphere Surface) Intersection {
	/*
        if ray does not intersect sphere, return no intersection
        compute ray's t value(s) at intersection(s)
        if ray's t is not a valid (between ray's min and max), return no intersection
        return intersection information

        NOTE: a ray can intersect a sphere in 0, 1, or 2 different points!
    */

	// calculate variables for quadratic equation
	a := math.square(ray.d.magnitude())
	b := ray.d.scale(2).dot(ray.e - sphere.o())
	c := math.square((ray.e - sphere.o()).magnitude()) - math.square(sphere.size)

	d := math.square(b) - 4 * a * c

	if d < 0 {
		return Intersection.nothing()
	}

	t1 := (-b - math.sqrt(d)) / (2 * a)
	t2 := (-b + math.sqrt(d)) / (2 * a)

	mut intersection1 := no_intersection
	mut intersection2 := no_intersection

	// if t values are within range, make intersections
	if ray.valid_t(t1) {
		intersection1 = Intersection{Frame.from_oz(ray.e.add(ray.d.scale(t1)), ray.d), Material{}, t1}
	}
	if ray.valid_t(t2) {
		intersection1 = Intersection{Frame.from_oz(ray.e.add(ray.d.scale(t2)), ray.d), Material{}, t2}
	}

	return Intersection.closer(intersection1, intersection2)
}

// Determines if given ray intersects given plane.
fn intersect_plane(ray Ray, plane Surface) Intersection {
	/*
        if ray does not intersect plane, return no intersection
        compute ray's t value at intersection with plane
        if ray's t is not a valid (between min and max), return no intersection
        return intersection information
    */

	// check to see if ray is parllel to plane
	if ray.d.dot(plane.normal()) == 0 {
		return Intersection.nothing()
	}

	// calculate t
	t := (plane.o() - ray.e).dot(plane.normal()) / ray.d.dot(plane.normal())

	if !ray.valid_t(t) {
		return Intersection.nothing()
	}

	return Intersection{Frame.from_oz(ray.e.add(ray.d.scale(t)), ray.d), Material{}, t}
}

// Determines if given ray intersects given surface.
fn intersect_surface(ray Ray, surface Surface) Intersection {
	// see `Shape` enum in `scene.v`
	return match surface.shape {
		.sphere { intersect_sphere(ray, surface) }
		.plane { intersect_plane(ray, surface) }
	}
}

// Determines if given ray intersects any surface in the scene.
fn intersect_scene(ray Ray, scene Scene) Intersection {
	mut closest := Intersection.nothing()

	/*
        for each surface in surfaces
            continue if ray did not hit surface ( ex: intersection.miss() )
            continue if new intersection is not closer than previous closest intersection
            set closest intersection to new intersection
    */

	for surface in scene.surfaces {
		intersection := intersect_surface(ray, surface)

		if intersection == no_intersection {
			continue
		}
		closest = closer_intersection(closest, intersection)
	}

	return closest // return closest intersection
}
