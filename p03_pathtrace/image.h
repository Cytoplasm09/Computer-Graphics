//
// Created by stonchev on 11/19/2025.
//

#ifndef IMAGE_H
#define IMAGE_H

#include <fstream>

#include "color.h"

using color = vec3;

class image {
public:
    image() : width(0), height(0), array_size(0), array(nullptr) {};

    image(const int width, const int height)
        : width(width), height(height)
    {
        array_size = width * height;
        array = new color[array_size];
    }

    ~image() { delete[] array; }

    image& operator=(const image& that) {
        if (array_size != that.array_size) throw std::logic_error("images must be the same size");

        width = that.width;
        height = that.height;
        array_size = that.array_size;

        // re-init array
        delete[] this->array;
        this->array = new color[array_size];

        for (int i=0; i<array_size; i++) this->array[i] = that.array[i];

        return *this;
    }

    color get_xy(const int x, const int y) const {
        return array[width * y + x];
    }

    void set_xy(const int x, const int y, const color& c) const {
        array[width * y + x] = c;
    }

    void write_image(const char filename[]) const {
        std::ofstream image_file(filename);

        image_file << "P3\n" << width << ' ' << height << "\n255\n";
        for (int i = 0; i < array_size; i++) {
            image_file << write_color(array[i]);
        }
    }


private:
    int width;
    int height;
    int array_size;
    color* array;
};

#endif //IMAGE_H