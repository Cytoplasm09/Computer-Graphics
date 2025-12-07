//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H

#include <fstream>
#include <json/json.h>

#include "camera.h"
#include "hittables/bvh.h"
#include "hittables/hittable_list.h"
#include "hittables/shapes/plane.h"
#include "hittables/shapes/sphere.h"
#include "math/color.h"

inline vec3 parseVector(Json::Value j) {
    return {j["x"].asDouble(), j["y"].asDouble(), j["z"].asDouble()};
}

inline color parseColorVec(Json::Value j) {
    return {j["r"].asDouble(), j["g"].asDouble(), j["b"].asDouble()};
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

    scene(const std::string& file) {
        std::ifstream ifs(file);

        Json::Value data;
        Json::CharReaderBuilder builder;
        std::string errors;
        bool ok = Json::parseFromStream(builder, ifs, &data, &errors);
        if (!ok) throw std::runtime_error("error while parsing JSON file: " + std::string(errors));


        // create the camera
        if (!data.isMember("camera")) throw std::runtime_error("no camera found in JSON");
        Json::Value camJSON = data["camera"];

        if (camJSON.isMember("aspect_ratio"))       cam.aspect_ratio      = camJSON["aspect_ratio"].asDouble();
        if (camJSON.isMember("image_width"))        cam.image_width       = camJSON["image_width"].asInt();
        if (camJSON.isMember("samples_per_pixel"))  cam.samples_per_pixel = camJSON["samples_per_pixel"].asInt();
        if (camJSON.isMember("max_depth"))          cam.max_depth         = camJSON["max_depth"].asInt();
        if (data.isMember("ambient_light_name"))    cam.background        = parseColor(data["ambient_light_name"].asString());

        if (camJSON.isMember("frame")) {
            Json::Value frameJSON = camJSON["frame"];
            if (frameJSON.isMember("fov"))    cam.vfov        = frameJSON["fov"].asDouble();
            if (frameJSON.isMember("eye"))    cam.look_from   = parseVector(frameJSON["eye"]);
            if (frameJSON.isMember("target")) cam.look_at     = parseVector(frameJSON["target"]);
            if (frameJSON.isMember("up"))     cam.vup         = parseVector(frameJSON["up"]);
        };

        // create each surface and its material
        for ( const auto& surface : data["surfaces"]) {
            auto shape = surface["shape"].asString();

            shared_ptr<material> mat;
            if (lightness(parseColor(surface["material"]["kt_name"])) > 0)
                mat = make_shared<dielectric>(surface["material"]["n_index"].asDouble());
            else
                mat = make_shared<metal>(parseColor(surface["material"]["kd_name"]), lightness(parseColor(surface["material"]["ks_name"])));

            std::clog << "current shape: " << shape << " - material:" << mat << std::endl;

            auto o = parseVector(surface["frame"]["o"]);
            auto u = parseVector(surface["frame"]["x"]);
            auto v = parseVector(surface["frame"]["y"]);


            if (shape == "plane") {
                world.add(make_shared<plane>(o, u, v, mat));
            }
            else { // assume shape is a sphere
                world.add(make_shared<sphere>(o, surface["size"].asDouble(), mat));
            }
        }
        //world = hittable_list(make_shared<bvh_node>(world));
    }
};

#endif //SCENE_H