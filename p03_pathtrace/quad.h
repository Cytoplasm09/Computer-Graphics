//
// Created by stonchev on 11/22/2025.
//

#ifndef QUAD_H
#define QUAD_H

#include <memory>

#include "plane.h"
#include "vec3.h"

class quad : public plane {
public:
    quad(const point3& Q, const vec3 u, const vec3& v, shared_ptr<material> mat)
        : plane(Q, u, v, mat) {}

    virtual bool is_interior(double a, double b, hit_record& rec) const {
        interval unit_interval = interval(0, 1);
        // Given the hit point in place coordinates, return false if it is outside the
        // limit, otherwise set the hit record UV coordinates and return true.

        if (!unit_interval.contains(a) || !unit_interval.contains(b)) return false;

        rec.u = a;
        rec.v = b;
        return true;
    }
};

#endif //QUAD_H