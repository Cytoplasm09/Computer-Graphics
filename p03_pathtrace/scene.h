//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H

#include <external/json/json.h>
#include <fstream>

#include "camera.h"
#include "hittable_list.h"

inline vec3 parseVector(Json::Value j) {
    return {j["x"].asDouble(), j["y"].asDouble(), j["z"].asDouble()};
}
inline color parseColor(Json::Value j) {
    return {j["r"].asDouble(), j["g"].asDouble(), j["b"].asDouble()};
}

class scene {
public:
    camera cam;
    hittable_list world;

    scene(const scene& other) : cam(other.cam), world(other.world) {}

    scene(const camera& cam, const hittable_list& world) : cam(cam), world(world) {}

    scene(const std::string& filename) {
        std::ifstream ifs(filename);

        Json::Value data;
        Json::CharReaderBuilder builder;
        std::string errors;
        bool ok = Json::parseFromStream(builder, ifs, &data, &errors);
        if (!ok) throw std::runtime_error(errors.c_str());


        if (!data.isMember("camera")) throw std::runtime_error("no camera found in JSON");
        Json::Value camJSON = data["camera"];

        if (camJSON.isMember("aspect_ratio"))       cam.aspect_ratio      = camJSON["aspect_ratio"].asDouble();
        if (camJSON.isMember("image_width"))        cam.image_width       = camJSON["image_width"].asInt();
        if (camJSON.isMember("samples_per_pixel"))  cam.samples_per_pixel = camJSON["samples_per_pixel"].asInt();
        if (camJSON.isMember("max_depth"))          cam.max_depth         = camJSON["max_depth"].asInt();
        if (camJSON.isMember("ambient_light_name")) cam.background        = parseColor(camJSON["ambient_light_name"]);

        if (camJSON.isMember("vfov"))cam.vfov       = camJSON["vfov"].asDouble();
        if (camJSON.isMember("eye"))cam.look_from   = parseVector(camJSON["frame"]["eye"]);
        if (camJSON.isMember("target"))cam.look_at  = parseVector(camJSON["frame"]["target"]);
        if (camJSON.isMember("up"))cam.look_at      = parseVector(camJSON["frame"]["up"]);
    }
};

#endif //SCENE_H