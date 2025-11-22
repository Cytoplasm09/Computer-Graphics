//
// Created by stonchev on 11/22/2025.
//

#ifndef DISK_H
#define DISK_H

#include "plane.h"

class disk : public plane {
public:
    disk(const point3& Q, const double r, const vec3 u, const vec3& v, shared_ptr<material> mat)
         : plane(Q, u, v, mat), r(r) {}

    virtual bool is_interior(double a, double b, hit_record& rec) const {
        interval unit_interval = interval(0, 1);
        // Given the hit point in place coordinates, return false if it is outside the
        // limit, otherwise set the hit record UV coordinates and return true.

        if (sqrt(a*a + b*b) > r) return false;

        rec.u = a;
        rec.v = b;
        return true;
    }
private:
    double r;
};

#endif //DISK_H