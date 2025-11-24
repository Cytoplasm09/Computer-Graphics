//
// Created by stonchev on 11/14/25.
//

#ifndef CAMERA_H
#define CAMERA_H

#include <mutex>
#include <thread>
#include <vector>

#include "hittable.h"
#include "material.h"
#include "image.h"

class camera {
public:
    double aspect_ratio = 1.0;   // Ratio of image width over height
    int image_width = 100;       // Rendered image width in pixel count
    int samples_per_pixel = 10;  // Count of random samples for each pixel
    int max_depth = 10;          // Maximum number of ray bounces into scene
    color background;            // Scene background color

    double vfov = 90;                  // Vertical field of view
    point3 look_from = point3(0,0,0);   // Point camera is looking from
    point3 look_at = point3(0,0,-1);    // Point camera is looking at
    vec3 vup = vec3(0,1,0);             // Camera-relative "up" direction

    double defocus_angle = 0;       // Variation angle of rays through each pixel
    double focus_dist = 10;         // Distance from camera look_from point to plane of perfect focus

    double width() const { return image_width; }
    double height() const { return image_height; }

    void initialize() {

        // Calculate height and make sure it is at least 1.
        image_height = static_cast<int>(image_width / aspect_ratio);
        image_height = (image_height < 1) ? 1 : image_height;

        sqrt_spp = int(std::sqrt(samples_per_pixel));
        pixel_samples_scale = 1.0 / (sqrt_spp * sqrt_spp);
        recip_sqrt_spp = 1.0 / sqrt_spp;

        center = look_from;

        // Determine veiwport dimensions
        auto theta = degrees_to_radians(vfov);
        auto h = tan(theta / 2);
        auto viewport_height = 2 * h * focus_dist;
        auto viewport_width = viewport_height * (static_cast<double>(image_width) / image_height);

        // Calculate the u, v, w unit basis vectors from the camera coordiante frame
        w = unit_vector(look_from - look_at);
        u = unit_vector(cross(vup, w));
        v = cross(w, u);

        // Calculate viewport vectors
        vec3 viewport_u = viewport_width * u;       // Vector across the viewport horizontal edge
        vec3 viewport_v = viewport_height * -v;     // Vector down the viewport vertical edge

        // Calculate delta vectors for each pixel
        pixel_delta_u = viewport_u / image_width;
        pixel_delta_v = viewport_v / image_height;

        // Calculate the location of the upper left pixel
        auto viewport_upper_left = center - (focus_dist * w) - viewport_u/2 - viewport_v/2;
        pixel00_loc = viewport_upper_left + (pixel_delta_u + pixel_delta_v) * 0.5;

        // Calculate the camera defocus disk basis vectors
        auto defocus_radius = focus_dist * tan(degrees_to_radians(defocus_angle/2));
        defocus_disk_u = u * defocus_radius;
        defocus_disk_v = v * defocus_radius;
    }

    color raytrace(int x, int y, const hittable& world) {
        color pixel_color(0, 0, 0);
        for (int s_j = 0; s_j < sqrt_spp; s_j++) {
            for (int s_i = 0; s_i < sqrt_spp; s_i++) {
                for (int sample = 0; sample < samples_per_pixel; sample++) {
                    ray r = get_ray(x, y, s_i, s_j);
                    pixel_color += ray_color(r, max_depth, world);
                }
            }
        }
        return pixel_samples_scale * pixel_color;
    }

private:
    int image_height;           // Rendered image height
    double pixel_samples_scale; // Color scale factor for a sum of pixel samples
    int sqrt_spp;               // Square root of the number of samples per pixel
    double recip_sqrt_spp;      // 1 / sqrt_spp
    point3 center;              // Camera center
    point3 pixel00_loc;         // Location of pixel 0, 0
    vec3 pixel_delta_u;         // Offest to pixel to the right
    vec3 pixel_delta_v;         // Offest to pixel bellow
    vec3 u, v, w;               // Camera frame basis vectors
    vec3 defocus_disk_u;        // Defocus disk horizontal radius
    vec3 defocus_disk_v;        // Defocus disk vertical radius


    ray get_ray(const int i, const int j, int s_i, int s_j) const {
        // Construct a camera ray originating from the defocus disk and directed at randomly
        // sampled point around the pixel location i, j, for stratified sample square s_i, s_j.

        const auto offset = sample_square_stratified(s_i, s_j);
        const auto pixel_sample = pixel00_loc
            + ((i + offset.x()) * pixel_delta_u)
            + ((j + offset.y()) * pixel_delta_v);

        // find ray direction
        const auto ray_origin = (defocus_angle <= 0) ? center : defocus_disk_sample();
        const auto ray_direction = pixel_sample - ray_origin;
        const auto ray_time = random_double();

        return {ray_origin, ray_direction, ray_time};
    }

    vec3 sample_square_stratified(int s_i, int s_j) const {
        // returns the vector to a random point in the suqare sub-pixel specificed by grid
        // indeces s_i and s_j, for an idealized unit square pixel [-.5, -.5] to [+.5, +.5]

        auto px = ((s_i + random_double()) * recip_sqrt_spp) - 0.5;
        auto py = ((s_j + random_double()) * recip_sqrt_spp) - 0.5;

        return vec3(px, py, 0);
    }

    static vec3 sample_square() {
        // Returns the vector to a random point in the [-.5, -.5]-]+.5,+.5] unit square
        return {random_double() - 0.5, random_double() - 0.5 ,0};
    }

    point3 defocus_disk_sample() const {
        // Returns a random point in the camera defocus disk
        auto p = random_in_unit_disk();
        return center + (p[0] * defocus_disk_u) + (p[1] * defocus_disk_v);
    }

    color ray_color(const ray& r, const int depth, const hittable& world) {
        // Check to see if we have exceeded ray bounce limit
        if (depth <= 0) return {0, 0, 0};

        hit_record rec;

        // If the ray hits nothing, return background color
        if (!world.hit(r, interval(0.001, infinity), rec))
            return background;

        ray scattered;
        color attenuation;
        const color color_from_emission = rec.mat->emitted(rec.u, rec.v, rec.p);

        if (!rec.mat->scatter(r, rec, attenuation, scattered)) {
            return color_from_emission;
        }

        color color_from_scatter = attenuation * ray_color(scattered, depth - 1, world);

        return color_from_emission + color_from_scatter;
    }
};

#endif //CAMERA_H