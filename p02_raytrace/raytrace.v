module main

import math
import gfx.images { Image }
import gfx.colors { Color }
import gfx.maths { Point }

// Computes image of scene using basic Whitted raytracer.
fn raytrace_image(scene Scene) Image {
    mut image := Image.new(scene.camera.resolution)

    /*
        if no anti-aliasing
            foreach image row (camera.resolution.height)
                foreach pixel in row (camera.resolution.width)
                    compute ray-camera parameters (u,v) for pixel
                    compute camera ray through pixel
                    intersect ray with scene
                    set pixel to color raytraced with ray (`irradiance`)
        else
            // camera.samples is total number of samples to take for each pixel.  see scene.v for details
            foreach image row
                foreach pixel in row
                    init accumulated color
                    foreach sample in y
                        foreach sample in x
                            compute ray-camera parameters (u,v) for pixel sample
                            compute camera ray through pixel sample
                            intersect ray with scene
                            accumulate color raytraced with ray (`irradiance`)
                    set pixel to average of accum color (scale by total number of samples)
        return rendered image
    */

    return image
}
