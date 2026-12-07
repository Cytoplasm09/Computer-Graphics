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
#include "hittables/shapes/disk.h"
#include "hittables/shapes/plane.h"
#include "hittables/shapes/quad.h"
#include "hittables/shapes/sphere.h"
#include "hittables/shapes/triangle.h"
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
    std::string name;

    scene(const scene& other) : cam(other.cam), world(other.world), name(other.name) {}

    scene(const camera& cam, const hittable_list& world) : cam(cam), world(world) {}

    scene(const camera& cam, const hittable_list& world, const std::string& name) : cam(cam), world(world), name(name) {}

    scene(const std::string& file, const int version) {
        if      (version==1) parseJsonV1(file);
        else if (version==2) parseJsonV2(file);
        else throw std::runtime_error("unsupported scene version");
    }

private:
    void parseJsonV1(const std::string& file) {
        name = file.substr(file.find_last_of('/') + 1);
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
        }

        // create each surface and its material
        for ( const auto& surface : data["surfaces"]) {
            auto shape = surface["shape"].asString();

            // create the material
            if (!surface.isMember("material")) throw std::runtime_error("no material found in shape " + std::string(shape));
            auto matJSON = surface["material"];
            shared_ptr<material> mat;

            // init material properties with default values
            auto kd = parseColor("white");
            auto ks = parseColor("black");
            auto n = 10.0;
            auto kr = parseColor("black");
            auto kt = 0.0;
            auto n_index = 1.0;

            // update material properties if specified in JSON
            if (matJSON.isMember("kd_name")) kd = parseColor(surface["material"]["kd_name"]);
            if (matJSON.isMember("ks_name")) ks = parseColor(surface["material"]["ks_name"]);
            if (matJSON.isMember("n")) n = surface["material"]["n"].asDouble();
            if (matJSON.isMember("kr_name")) kr = parseColor(surface["material"]["kr_name"]);
            if (matJSON.isMember("kt_name")) kt = lightness(parseColor(surface["material"]["kt_name"]));
            if (matJSON.isMember("n_index")) n_index = surface["material"]["n_index"].asDouble();

            if (kt > 0)
                mat = make_shared<dielectric>(n_index);
            else if (n > 10)
                mat = make_shared<metal>(kd, n);
            else
                mat = make_shared<lambertian>(kd);

            auto o = parseVector(surface["frame"]["o"]);
            auto u = parseVector(surface["frame"]["x"]);
            auto v = parseVector(surface["frame"]["y"]);


            if (shape == "plane") {
                world.add(make_shared<plane>(o, u, v, mat));
            }
            else { // assume shape is a sphere
                auto radius = 1.0;
                if (surface.isMember("size")) radius = surface["size"].asDouble();
                world.add(make_shared<sphere>(o, radius, mat));
            }
        }

        for ( const auto& light : data["lights"]) {
            if (!light.isMember("frame")) throw std::runtime_error("no light frame found");
            auto pos = parseVector(light["frame"]["o"]);
            auto mat = make_shared<diffuse_light>(parseColor(light["kl"]) * 0.1);
            world.add(make_shared<sphere>(pos, 1, mat));
        }

        //world = hittable_list(make_shared<bvh_node>(world));
    }

    void parseJsonV2(const std::string& file) {
        name = file;
        std::ifstream ifs(file);

        Json::Value data;
        Json::CharReaderBuilder builder;
        std::string errors;
        bool ok = Json::parseFromStream(builder, ifs, &data, &errors);
        if (!ok) throw std::runtime_error("error while parsing JSON file: " + std::string(errors));

        if (data.isMember("name")) name = data["name"].asString();

        // create the camera
        if (!data.isMember("camera")) throw std::runtime_error("no camera found in JSON");
        Json::Value camJSON = data["camera"];

        if (camJSON.isMember("aspect_ratio"))       cam.aspect_ratio      = camJSON["aspect_ratio"].asDouble();
        if (camJSON.isMember("image_width"))        cam.image_width       = camJSON["image_width"].asInt();
        if (camJSON.isMember("samples_per_pixel"))  cam.samples_per_pixel = camJSON["samples_per_pixel"].asInt();
        if (camJSON.isMember("max_depth"))          cam.max_depth         = camJSON["max_depth"].asInt();
        if (data.isMember("background"))            cam.background        = parseColor(data["background"]);


        if (camJSON.isMember("vfov"))           cam.vfov            = camJSON["vfov"].asDouble();
        if (camJSON.isMember("look_from"))      cam.look_from       = parseVector(camJSON["look_from"]);
        if (camJSON.isMember("look_at"))        cam.look_at         = parseVector(camJSON["look_at"]);
        if (camJSON.isMember("vup"))            cam.vup             = parseVector(camJSON["vup"]);
        if (camJSON.isMember("defocus_angle"))  cam.defocus_angle   = camJSON["defocus_angle"].asDouble();

        std::map<std::string, shared_ptr<material>> materials;

        // create each material
        for ( const auto& matName : data["materials"].getMemberNames()) {
            auto matJSON = data["materials"][matName];
            auto type = matJSON["type"].asString();

            if (type == "lambertian") {
                auto albedo = parseColor(matJSON["albedo"]);
                materials[matName] = make_shared<lambertian>(albedo);
            }
            else if (type == "metal") {
                auto albedo = parseColor(matJSON["albedo"]);
                auto fuzz = matJSON.isMember("fuzz") ? matJSON["fuzz"].asDouble() : 0.0;
                materials[matName] = make_shared<metal>(albedo, fuzz);
            }
            else if (type == "dielectric") {
                auto refraction_index = matJSON["refraction_index"].asDouble();
                materials[matName] = make_shared<dielectric>(refraction_index);
            }
            else if (type == "diffuse_light") {
                auto emit = parseColor(matJSON["emit"]);
                materials[matName] = make_shared<diffuse_light>(emit);
            }
            else if (type == "checker_texture") {
                auto scale = matJSON["scale"].asDouble();
                auto color1 = parseColor(matJSON["color1"]);
                auto color2 = parseColor(matJSON["color2"]);
                auto checker = make_shared<checker_texture>(scale, color1, color2);
                materials[matName] = make_shared<lambertian>(checker);
            }
            else if (type == "image_texture") {
                auto filename = matJSON["filename"].asString();
                auto img_tex = make_shared<image_texture>(filename.data());
                materials[matName] = make_shared<lambertian>(img_tex);
            }
            else throw std::runtime_error("unknown material type: " + matName);

        }

        // create each surface
        for ( const auto& surface : data["surfaces"]) {
            auto shape = surface["shape"].asString();

            // get the material from the map
            auto mat_name = surface["material"].asString();
            if (materials.find(mat_name) == materials.end()) {
                throw std::runtime_error("material " + mat_name + " not found in materials list");
            }
            auto mat = materials[mat_name];

            // get point locations and frames
            auto q = surface.isMember("q") ? parseVector(surface["q"]) : vec3{0,0,0};
            auto u = surface.isMember("u") ? parseVector(surface["u"]) : vec3{0,1,0};
            auto v = surface.isMember("v") ? parseVector(surface["v"]) : vec3{1,0,0};

            if (shape == "sphere") {
                auto center = parseVector(surface["center"]);
                auto radius = surface["radius"].asDouble();

                // Check if it's a moving sphere
                if (surface.isMember("center2")) {
                    auto center2 = parseVector(surface["center2"]);
                    world.add(make_shared<sphere>(center, center2, radius, mat));
                } else {
                    world.add(make_shared<sphere>(center, radius, mat));
                }
            }
            else if (shape == "quad") {
                world.add(make_shared<quad>(q, u, v, mat));
            }
            else if (shape == "triangle") {
                world.add(make_shared<triangle>(q, u, v, mat));
            }
            else if (shape == "disk") {
                auto center = parseVector(surface["center"]);
                auto radius = surface["radius"].asDouble();
                world.add(make_shared<disk>(center, radius, u, v, mat));
            }
            else if (shape == "box") {
                auto point_a = parseVector(surface["point_a"]);
                auto point_b = parseVector(surface["point_b"]);

                shared_ptr<hittable> box_obj = box(point_a, point_b, mat);

                // Check for transformations
                if (surface.isMember("rotation_y")) {
                    auto angle = surface["rotation_y"].asDouble();
                    box_obj = make_shared<rotate_y>(box_obj, angle);
                }
                if (surface.isMember("translation")) {
                    auto trans = parseVector(surface["translation"]);
                    box_obj = make_shared<translate>(box_obj, trans);
                }
                world.add(box_obj);
            }
        }

        if (data.isMember("bvh") && data["bvh"].asBool())
            world = hittable_list(make_shared<bvh_node>(world));
    }
};

#endif //SCENE_H