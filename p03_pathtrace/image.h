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
    // default constructor
    image() : width(0), height(0), array_size(0), array(nullptr) {};

    image(const int width, const int height)
        : width(width), height(height)
    {
        array_size = width * height;
        array = new color[array_size];
    }

    // copy constructor
    image(const image& other) {
        width = other.width;
        height = other.height;
        array_size = other.array_size;

        this->array = new color[array_size];

        for (int i=0; i<array_size; i++) {
            this->array[i] = other.array[i];
        }
    }

    ~image() { delete[] array; }

    // copy assigment
    image& operator=(const image& that) {
        // re-init array
        delete[] this->array;

        width = that.width;
        height = that.height;
        array_size = that.array_size;

        this->array = new color[array_size];

        for (int i=0; i<array_size; i++) {
            this->array[i] = that.array[i];
        }

        return *this;
    }

    color get_xy(const int x, const int y) const {
        if (x < 0 || x >= width || y < 0 || y >= height) { throw std::out_of_range("x or y is out of range"); }
        return array[width * y + x];
    }

    void set_xy(const int x, const int y, const color& c) {
        if (x < 0 || x >= width || y < 0 || y >= height) { throw std::out_of_range("x or y is out of range"); }
        array[width * y + x] = c;
    }

    void write_image(const char filename[]) const {
        std::ofstream image_file(filename);

        image_file << "P3\n" << width << ' ' << height << "\n255\n";
        for (int i = 0; i < array_size; i++) {
            write_color(image_file, array[i]);
        }
    }


private:
    int width;
    int height;
    int array_size;
    color* array;
};

#endif //IMAGE_H