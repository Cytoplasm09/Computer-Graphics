cmake_minimum_required(VERSION 4.0)
project(.)

set(CMAKE_CXX_STANDARD 14)

include_directories(.)

add_executable(p03_pathtrace
        color.h
        vec3.h
        main.cpp
        ray.h
        hittable.h
        sphere.h
        hittable_list.h
        pathtrace.h
        interval.h
        camera.h
        material.h
        image.h
        aabb.h
        bvh.h
        texture.h
        scene.h
        include/rtw_stb_image.h
        quad.h
        triangle.h
        plane.h
        disk.h
        render.h)

find_package(jsoncpp CONFIG REQUIRED)
target_link_libraries(p03_pathtrace PRIVATE JsonCpp::JsonCpp)