module maths


// `Frame` describes a coordinate frame in 3D space
// NOTE: there are many methods with prefix `w2l_` and `l2w_` that can convert `Point`s, `Vector`s,
//       `Direction`s, `Normal`s, `Ray`s from a world frame to local frame or vice versa.
pub struct Frame {
pub:
    o Point     = origin
    x Direction = x_axis
    y Direction = y_axis
    z Direction = z_axis

    // alternative "LookAt" definition
    // unused if eye == target or up is bad direction (zero length)
    eye    Point     = origin
    target Point     = origin
    up     Direction = no_direction
}





/*******************************************************
 * constructors
 ******************************************************/

// constructor for `Frame` where only the origin (`o`) and Z-axis (`z`) are given.
// the other axes (`x` and `y`) are chosen randomly, but all axes will be orthonormal.
pub fn Frame.from_oz(o Point, z VecDirNor) Frame {
    v := Direction.rand()
    xd := v.cross(z).direction()
    yd := z.cross(xd).direction()
    zd := z.direction()
    return Frame{ o:o, x:xd, y:yd, z:zd }
}

// constructor for `Frame` where only the origin (`o`), X-axis (`x`), and Y-axis (`y`) are given.
// the Z-axis (`z`) is chosen to be perpendicular to `x` and `y`.
pub fn Frame.from_oxy(o Point, x VecDirNor, y VecDirNor) Frame {
    xd := x.direction()
    zd := xd.cross(y).direction()
    yd := zd.cross(xd).direction()  // make sure orthonormal
    return Frame{ o:o, x:xd, y:yd, z:zd }
}

// constructor for `Frame`, but the properties are specified indirectly as though it were a camera.
//
// - `eye` is the `Point` of origin, the position of the focal point of camera (same as `frame.o`).
// - `target` is the `Point` at which the camera is aiming or looking (`target` &rarr; `eye` defines Z-axis, `frame.z`).
// - `up` is the `Direction` that defines which way is up, controlling the roll of camera (same as `frame.y`).
pub fn Frame.lookat(eye Point, target Point, up VecDir) Frame {
    o := eye
    zd := target.direction_to(eye)  // point away from scene
    xd := up.cross(zd).direction()
    yd := zd.cross(xd).direction()
    return Frame{ o:o, x:xd, y:yd, z:zd }
}




/*******************************************************
 * conversion methods
 ******************************************************/

// converts lookat fields (`eye`,`target`,`up`) to standard frame (`o`,`x`,`y`,`z`)
pub fn (f Frame) as_frame() Frame {
    if f.is_lookat() {
        return Frame.lookat(f.eye, f.target, f.up)
    }
    return f
}

// returns true if given frame has lookat fields
pub fn (f Frame) is_lookat() bool {
    return f.eye != f.target && f.up != no_direction
}

// returns distance between lookat eye and target
pub fn (f Frame) lookat_distance() f64 {
    return f.eye.distance_to(f.target)
}



/*******************************************************
 * transformation methods
 ******************************************************/

type Transformable = Point | Vector | Direction | Normal | Ray

// transform `Point` from world to local space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) w2l_point(p Point) Point {
    v := f.o.vector_to(p)
    x := f.x.as_vector().dot(v)
    y := f.y.as_vector().dot(v)
    z := f.z.as_vector().dot(v)
    return Point{ x, y, z }
}
// transform `Point` from local to world space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) l2w_point(p Point) Point {
    x := f.x.scale(p.x)
    y := f.y.scale(p.y)
    z := f.z.scale(p.z)
    return f.o.add(x + y + z)
}

// transform `Vector` from world to local space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) w2l_vector(v Vector) Vector {
    x := f.x.as_vector().dot(v)
    y := f.y.as_vector().dot(v)
    z := f.z.as_vector().dot(v)
    return Vector{ x, y, z }
}
// transform `Vector` from local to world space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) l2w_vector(v Vector) Vector {
    x := f.x.scale(v.x)
    y := f.y.scale(v.y)
    z := f.z.scale(v.z)
    return x + y + z
}

/* NOTE: since frame axes are orthonormal and the
 *       direction/normal input is normalized, we
 *       do not need to normalize the result. */

// transform `Direction` from world to local space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) w2l_direction(d Direction) Direction {
    v := d.as_vector()
    x := f.x.as_vector().dot(v)
    y := f.y.as_vector().dot(v)
    z := f.z.as_vector().dot(v)
    return Direction{ x, y, z }
}
// transform `Direction` from local to world space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) l2w_direction(d Direction) Direction {
    vl := d.as_vector()
    vw := f.x.scale(vl.x) + f.y.scale(vl.y) + f.z.scale(vl.z)
    return Direction{ vw.x, vw.y, vw.z }
}

// transform `Normal` from world to local space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) w2l_normal(n Normal) Normal {
    v := n.as_vector()
    x := f.x.as_vector().dot(v)
    y := f.y.as_vector().dot(v)
    z := f.z.as_vector().dot(v)
    return Normal{ x, y, z }
}
// transform `Normal` from local to world space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) l2w_normal(n Normal) Normal {
    vl := n.as_vector()
    vw := f.x.scale(vl.x) + f.y.scale(vl.y) + f.z.scale(vl.z)
    return Normal{ vw.x, vw.y, vw.z }
}

/* NOTE: since frame axes are orthonormal and the
 *       ray's direction is normalized, we do not
 *       need to scale t_min or t_max. */

// transform `Ray` from world to local space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) w2l_ray(r Ray) Ray {
    return Ray{
        e: f.w2l_point(r.e),
        d: f.w2l_direction(r.d),
        t_min: r.t_min,
        t_max: r.t_max,
    }
}
// transform `Ray` from local to world space
// NOTE: assuming local `Frame` is defined with respect to world
pub fn (f Frame) l2w_ray(r Ray) Ray {
    return Ray{
        e: f.l2w_point(r.e),
        d: f.l2w_direction(r.d),
        t_min: r.t_min,
        t_max: r.t_max,
    }
}


// updates `Frame` after loading `Scene` by converting lookat to oxyz
pub fn (frame Frame) update_struct_after_load() Frame {
    return frame.as_frame()
}



