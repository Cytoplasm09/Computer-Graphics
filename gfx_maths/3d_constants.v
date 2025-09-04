module gfx_maths

/*******************************************************
 * useful constants
 ******************************************************/

// world origin `Point` (0,0,0) of 3D world
pub const origin = Point{ 0, 0, 0 }
// major X-axis `Direction` that points in the positive X
pub const x_axis  = Direction{ 1, 0, 0 }
// major Y-axis `Direction` that points in the positive Y
pub const y_axis  = Direction{ 0, 1, 0 }
// major Z-axis `Direction` that points in the positive Z
pub const z_axis  = Direction{ 0, 0, 1 }

// used to indicate no `Direction`  (NOTE: not an actual `Direction`)
pub const no_direction = Direction{ 0, 0, 0 }

// used to indicate no `Ray`  (NOTE: not an actual `Direction`)
pub const no_ray = Ray{ e:origin d:no_direction}

// `frame_standard` is a standard `Frame`, with origin at world origin, and x,y,z pointing along major axes
pub const frame_standard = Frame{
    o: origin,  // world origin (0,0,0)
    x: x_axis,  // major X-axis (1,0,0)
    y: y_axis,  // major Y-axis (0,1,0)
    z: z_axis,  // major Z-axis (0,0,1)
}
