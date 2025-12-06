//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H

#include <fstream>
#include <json/json.h>

#include "camera.h"
#include "hittables/hittable_list.h"
#include "hittables/shapes/plane.h"
#include "hittables/shapes/sphere.h"

inline vec3 parseVector(Json::Value j) {
    return {j["x"].asDouble(), j["y"].asDouble(), j["z"].asDouble()};
}

inline color parseColorVec(Json::Value j) {
    return {j["r"].asDouble(), j["g"].asDouble(), j["b"].asDouble()};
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

inline color parseColor(const Json::Value &j) {
    if (j.isString()) {
        const auto s = j.asString();
        if (s.at(0) == '#') return parseColorHex(s);
        return parseColorName(s);
    }
    if (j.isObject()) return parseColorVec(j);

    return {};
}


class scene {
public:
    camera cam;
    hittable_list world;

    scene(const scene& other) : cam(other.cam), world(other.world) {}

    scene(const camera& cam, const hittable_list& world) : cam(cam), world(world) {}

    scene(const std::string& files) {
        std::ifstream ifs(files);
        if (ifs.is_open()) std::clog << "file opened: " << files << std::endl;

        Json::Value data;
        Json::CharReaderBuilder builder;
        std::string errors;
        bool ok = Json::parseFromStream(builder, ifs, &data, &errors);
        if (!ok) throw std::runtime_error("error while parsing JSON file: " + std::string(errors.c_str()));


        // create the camera
        if (!data.isMember("camera")) throw std::runtime_error("no camera found in JSON");
        Json::Value camJSON = data["camera"];

        if (camJSON.isMember("aspect_ratio"))       cam.aspect_ratio      = camJSON["aspect_ratio"].asDouble();
        if (camJSON.isMember("image_width"))        cam.image_width       = camJSON["image_width"].asInt();
        if (camJSON.isMember("samples_per_pixel"))  cam.samples_per_pixel = camJSON["samples_per_pixel"].asInt();
        if (camJSON.isMember("max_depth"))          cam.max_depth         = camJSON["max_depth"].asInt();
        if (data.isMember("ambient_light_name"))    cam.background        = parseColor(data["ambient_light_name"].asString());

        if (camJSON.isMember("frame")) {
            Json::Value frameJSON = data["frame"];
            if (frameJSON.isMember("fov"))   cam.vfov        = frameJSON["fov"].asDouble();
            if (frameJSON.isMember("eye"))    cam.look_from   = parseVector(frameJSON["eye"]);
            if (frameJSON.isMember("target")) cam.look_at     = parseVector(frameJSON["target"]);
            if (frameJSON.isMember("up"))     cam.vup         = parseVector(frameJSON["up"]);
        }

        // create each surface and its material
        for ( const auto& surface : data["surfaces"]) {
            auto shape = surface["shape"].asString();

            auto material = make_shared<metal>(parseColor(surface["material"]["kd_name"]), 3.0);

            auto origin = parseVector(surface["frame"]["o"]);
            auto u = parseVector(surface["frame"]["x"]);
            auto v = parseVector(surface["frame"]["y"]);


            if (shape == "plane") {
                world.add(make_shared<plane>(origin, u, v, material));
            }
            else if (shape == "sphere") {
                world.add(make_shared<sphere>(origin, surface["size"].asInt(), material));
            }
            else {
                world.add(make_shared<sphere>(origin, surface["size"].asInt(), material));
                //throw std::runtime_error("unknown shape " + shape);
            }
        }
        //world = hittable_list(make_shared<bvh_node>(world));
    }
};

#endif //SCENE_H