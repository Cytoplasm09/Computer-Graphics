//
// Created by stonchev on 11/22/2025.
//

#ifndef TRIANGLE_H
#define TRIANGLE_H

#include "plane.h"

class triangle : public plane {
public:
    triangle(const point3& Q, const vec3 u, const vec3& v, shared_ptr<material> mat)
         : plane(Q, u, v, mat) {}

    virtual bool is_interior(double a, double b, hit_record& rec) const {
        interval unit_interval = interval(0, 1);
        // Given the hit point in place coordinates, return false if it is outside the
        // limit, otherwise set the hit record UV coordinates and return true.

        if (a < 0 || b < 0 || a + b > 1) return false;

        rec.u = a;
        rec.v = b;
        return true;
    }
};

#endif //TRIANGLE_H