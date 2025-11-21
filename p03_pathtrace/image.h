//
// Created by stonchev on 11/19/2025.
//

#ifndef IMAGE_H
#define IMAGE_H

#include <fstream>
#include <vector>

class image {
public:

    image(const int width, const int height)
        : width(width), height(height)
    {
        array.resize(width * height);
    }

    image(const image& other) : width(other.width), height(other.height), array(other.array) {}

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
        for (int i = 0; i < array.size(); i++) {
            write_color(image_file, array[i]);
        }
    }


private:
    int width;
    int height;
    std::vector<color> array;
};

#endif //IMAGE_H