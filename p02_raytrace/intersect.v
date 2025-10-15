module main

import math
import gfx.maths { Ray, Point, Frame }

// Determines if given ray intersects given sphere.
fn intersect_sphere(ray Ray, sphere Surface) Intersection {
    /*
        if ray does not intersect sphere, return no intersection
        compute ray's t value(s) at intersection(s)
        if ray's t is not a valid (between ray's min and max), return no intersection
        return intersection information

        NOTE: a ray can intersect a sphere in 0, 1, or 2 different points!
    */

    return Intersection.nothing()
}

// Determines if given ray intersects given plane.
fn intersect_plane(ray Ray, plane Surface) Intersection {
    /*
        if ray does not intersect plane, return no intersection
        compute ray's t value at intersection with plane
        if ray's t is not a valid (between min and max), return no intersection
        return intersection information
    */

    return Intersection.nothing()
}

// Determines if given ray intersects given surface.
fn intersect_surface(ray Ray, surface Surface) Intersection {
    // see `Shape` enum in `scene.v`
    return match surface.shape {
        .sphere { intersect_sphere(ray, surface) }
        .plane  { intersect_plane(ray, surface) }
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

    return closest  // return closest intersection
}
