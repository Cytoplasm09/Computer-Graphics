//
// Created by stonchev on 11/12/25.
//

#include "color.h"
#include "vec3.h"
#include "ray.h"

#include <iostream>

double hit_sphere(const point3& center, double radius, const ray& r) {
    vec3 oc = center - r.origin();
    auto a = r.direction().length_squared();
    auto h = dot(r.direction(), oc);
    auto c = oc.length_squared() - radius * radius;
    auto discriminant = h*h - a*c;

    if (discriminant < 0) return -1.0;
    return (h - sqrt(discriminant)) / a;
}

color ray_color(const ray& r) {
    // create and raytrace a sphere
    auto t = hit_sphere(point3(0, 0, -1), 0.5, r);
    if (t > 0.0) {
        vec3 N = unit_vector(r.at(t) - point3(0, 0, -1));
        return color(N.x()+1, N.y()+1, N.z()+1) * 0.5;
    }

    // blue gradiant background
    vec3 unit_direction = unit_vector(r.direction());
    const double a = 0.5*(unit_direction.y() + 1.0);
    return color(1.0, 1.0, 1.0)*(1.0-a) + color(0.5, 0.7, 1.0)*a;
}

int main() {
    auto aspect_ratio = 16.0 / 9.0;
    int image_width = 400;

    // Calculate height and make sure it is at least 1.
    int image_height = int(image_width / aspect_ratio);
    image_height = (image_height < 1) ? 1 : image_height;

    // Camera

    auto focal_length = 1.0;
    auto viewport_height = 2.0;
    auto viewport_width = viewport_height * (double(image_width) / image_height);
    auto camera_center = point3(0, 0, 0);

    // Calculate viewport vectors
    auto viewport_u = vec3(viewport_width, 0, 0);
    auto viewport_v = vec3(0, -viewport_height, 0);

    // Calculate delta vectors for each pixel
    auto pixel_delta_u = viewport_u / image_width;
    auto pixel_delta_v = viewport_v / image_height;

    // Calculate the location of the upper left pixel
    auto viewport_upper_left = camera_center - vec3(0, 0, focal_length) - viewport_u/2 - viewport_v/2;
    auto pixel00_loc = viewport_upper_left + (pixel_delta_u + pixel_delta_v) * 0.5;


    // Render

    std::cout << "P3\n" << image_width << ' ' << image_height << "\n255\n";

    for (int y = 0; y < image_height; y++) {
        std::clog << "\rScanlines remaining: " << image_height - y - 1 << ' ' << std::flush;
        for (int x = 0; x < image_width; x++) {
            auto pixel_center = pixel00_loc + (pixel_delta_u * x ) + (pixel_delta_v * y);
            auto ray_direction = pixel_center - camera_center;

            auto r = ray(camera_center, ray_direction);

            color pixel_color = ray_color(r);
            write_color(std::cout, pixel_color);
        }
    }

    std::clog << "\rDone.                      \n";
    return 0;
}