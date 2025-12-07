//
// Created by stonchev on 11/12/25.
//

#ifndef COLOR_H
#define COLOR_H

#include "interval.h"
#include "vec3.h"

using color = vec3;

inline double linear_to_gamma(double linear_component) {
    if (linear_component> 0) return sqrt(linear_component);
    return 0;
}

void write_color(std::ostream& file, const color& pixel_color) {
    auto r = pixel_color.x();
    auto g = pixel_color.y();
    auto b = pixel_color.z();

    // Apply a linear to gamma transform of gamma 2
    r = linear_to_gamma(r);
    g = linear_to_gamma(g);
    b = linear_to_gamma(b);

    // Translate [0, 1] component values to byte range [0, 255]
    static const interval intensity = interval(0.000, 0.999);
    int rbyte = int(256 * intensity.clamp(r));
    int gbyte = int(256 * intensity.clamp(g));
    int bbyte = int(256 * intensity.clamp(b));

    // Write out the pixel color components
    file << rbyte << ' ' << gbyte << ' ' << bbyte << '\n';
}

inline color parseColorHex(std::string s) {
    int r = std::stoi(s.substr(1, 2), nullptr, 16);
    int g = std::stoi(s.substr(3, 2), nullptr, 16);
    int b = std::stoi(s.substr(5, 2), nullptr, 16);
    return {r / 255.0, g / 255.0, b / 255.0};
}

inline color parseColorName(std::string s) {
    if (s == "red")        return {1.0, 0.0, 0.0};
    if (s == "yellow")     return {1.0, 1.0, 0.0};
    if (s == "green")      return {0.0, 1.0, 0.0};
    if (s == "cyan")       return {0.0, 1.0, 1.0};
    if (s == "blue")       return {0.0, 0.0, 1.0};
    if (s == "magenta")    return {1.0, 0.0, 1.0};
    if (s == "brown")      return {0.7, 0.5, 0.0};

    if (s == "black")      return {0.0, 0.0, 0.0};
    if (s == "gray")       return {0.2, 0.2, 0.2};
    if (s == "midgray")    return {0.5, 0.5, 0.5};
    if (s == "lightgray")  return {0.7, 0.7, 0.7};
    if (s == "white")      return {1.0, 1.0, 1.0};

    if (s == "desat_red")    return {1.0, 0.7, 0.7};
    if (s == "desat_green")  return {0.7, 1.0, 0.7};

    // TU colors (using normalized 0–1 range)
    if (s == "tu_purple") return {82  / 255.0,  45 / 255.0, 114 / 255.0};
    if (s == "tu_gold")   return {193 / 255.0, 160 / 255.0,  39 / 255.0};
    if (s == "tu_iron")   return {178 / 255.0, 180 / 255.0, 190 / 255.0};
    if (s == "tu_night")  return {27  / 255.0,  54 / 255.0,  95 / 255.0};
    if (s == "tu_plunge") return {0   / 255.0, 175 / 255.0, 206 / 255.0};
    if (s == "tu_sunset") return {222 / 255.0,  79 / 255.0,  61 / 255.0};

    // if nothing matches, throw an exception
    throw std::runtime_error("unknown color name " + s);
}

inline double lightness(color c) {
    return (c[0] + c[1] + c[2]) / 3;
}

#endif //COLOR_H