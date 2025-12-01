//
// Created by stonchev on 11/21/2025.
//

#ifndef SCENE_H
#define SCENE_H


#include "camera.h"
#include "hittable_list.h"

class scene {
public:
    camera cam;
    hittable_list world;

    scene(const scene& other) : cam(other.cam), world(other.world) {}

    scene(const camera& cam, const hittable_list& world) : cam(cam), world(world) {}
};

#endif //SCENE_H