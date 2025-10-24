module main

import math { acos, atan, cos, sin, sqrt, square }
import gfx.maths { Direction, Frame, Ray }

// Determines if given ray intersects given sphere.
fn intersect_sphere(ray Ray, sphere Surface) Intersection {
	/*
        if ray does not intersect sphere, return no intersection
        compute ray's t value(s) at intersection(s)
        if ray's t is not a valid (between ray's min and max), return no intersection
        return intersection information

        NOTE: a ray can intersect a sphere in 0, 1, or 2 different points!
    */

	// define circle parameters
	r := sphere.size
	center := sphere.o()

	// calculate variables for quadratic equation
	a := ray.d.length_squared()
	b := ray.d.scale(2).dot(ray.e - center)
	c := (ray.e - center).length_squared() - square(r)

	d := square(b) - 4 * a * c

	if d < 0 {
		return Intersection.nothing()
	}

	t1 := (-b - sqrt(d)) / (2 * a)
	t2 := (-b + sqrt(d)) / (2 * a)
	mut t := -1.0

	// figure out which t is in front and in range
	if t1 < t2 && ray.valid_t(t1) {
		t = t1
	} else if t2 < t1 && ray.valid_t(t2) {
		t = t2
	} else {
		return Intersection.nothing()
	}

	// calculate shading frame values
	o := ray.e.add(ray.d.scale(t))
	z := (o - center).scale(1 / r).as_direction()
	theta := acos(z.z)
	omega := atan(z.y)
	x := Direction{sin(omega), cos(omega), 0}
	y := Direction{cos(theta) * cos(omega), cos(theta) * sin(omega), sin(theta)}

	// calculate material values

	return Intersection{Frame{
		o: o
		x: x
		y: y
		z: z
	}, Material{}, t}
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

	// calculate t and makes its in range of ray
	t := (plane.o() - ray.e).dot(plane.normal()) / ray.d.dot(plane.normal())
	if !ray.valid_t(t) {
		return Intersection.nothing()
	}

	// calculate shading frame values
	o := ray.e.add(ray.d.scale(t))
	x := plane.frame.x
	y := plane.frame.y
	z := plane.frame.z

	// calculate material values
	// kd :=
	// ks :=
	// n :=
	// kr :=

	return Intersection{Frame{
		o: o
		x: x
		y: y
		z: z
	}, Material{}, t}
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
