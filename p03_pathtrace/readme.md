# Path Tracer (C++)

A multithreaded Monte Carlo path tracer written from scratch in C++17. It renders physically based global illumination: soft shadows, color bleeding, glossy and mirror reflections, glass refraction, area lights, depth of field and motion blur. Scenes can be built in code or loaded from JSON files.

![Final scene](pngs/final_scene.png)

## Highlights

The rendering core follows Peter Shirley's [*Ray Tracing in One Weekend*](https://raytracing.github.io/) book series. On top of it I designed my own rendering pipeline, threading model and scene format.

**Rendering (based on the book series)**
- Unidirectional path tracing with recursive ray scattering up to a maximum bounce depth
- Materials: Lambertian diffuse, fuzzy metal, dielectric glass (Snell's law and Schlick's Fresnel approximation), emissive area lights
- Textures: solid color, 3D checker, image textures (via `stb_image`) with sphere UV mapping
- Thin-lens camera with defocus blur, motion blur (time-sampled rays and moving spheres)
- Bounding Volume Hierarchy (BVH) over axis-aligned bounding boxes for fast ray–scene intersection
- Instancing transforms (`translate`, `rotate_y`) and box primitives
- Stratified pixel sampling to reduce noise

**My own additions beyond the books**
- **Multithreaded renderer.** Pixels are split across about 90% of the available hardware threads. Each thread renders into a private buffer, and the buffers are merged into the final image under a mutex, so threads never contend while tracing.
- **Live terminal progress display.** A separate logging thread redraws a progress bar per worker thread, plus elapsed time and total completion, using ANSI escape codes. The book's single-line progress output doesn't work with multiple threads.
- **Rendering pipeline split into clear stages:** `scene` (world + camera), `camera` (ray generation and shading), `render` (threading and logging) and `image` (in-memory framebuffer and PPM output).
- **Generalized planar primitives.** A `plane` base class handles ray–plane intersection and planar UV coordinates. `quad`, `triangle` and `disk` derive from it and override only an `is_interior` test, which makes adding new planar shapes a few lines of code.
- **JSON scene loader** (via [JsonCpp](https://github.com/open-source-parsers/jsoncpp)) with two schemas:
  - **v2 (native):** named, reusable materials; spheres (static or moving), quads, triangles, disks and boxes with rotation and translation; textures; an optional BVH; colors as RGB objects, hex strings (`"#ff8800"`) or color names.
  - **v1 (legacy):** loads scene files from my earlier [ray tracer](../p02_raytrace). It maps that renderer's Phong-style materials to physically based ones and turns point lights into emissive spheres, so the same scenes can be compared across both renderers.

## Gallery

### Scenes from the book series

| | |
|:-:|:-:|
| ![](pngs/cornell_box.png) <br> Cornell box: area light, color bleeding, instanced boxes | ![](pngs/bouncing_spheres.png) <br> Random spheres: motion blur, depth of field, BVH |
| ![](pngs/simple_light.png) <br> Emissive sphere and quad lights | ![](pngs/earth.png) <br> Image texture mapped onto a sphere |
| ![](pngs/checkered_shapes.png) <br> 3D checker texture | ![](pngs/quads.png) <br> Quad primitives |

### Custom primitives

![](pngs/more_shapes.png)

Triangles and disks (my additions), built on the shared `plane` base class alongside the quad.

### Scenes loaded from JSON

These scenes are defined in [`input/`](input) and loaded with the v2 loader. The scene files were generated with AI assistance to stress-test the loader and materials.

| | |
|:-:|:-:|
| ![](pngs/neon_room.png) <br> Neon room: colored area lights reflecting off chrome | ![](pngs/floating_pyramids.png) <br> Floating pyramids built from triangles and disks |

![](pngs/ring_world.png)

### Ray tracer scenes, re-rendered with path tracing

The same scene files from my [V ray tracer](../p02_raytrace), loaded with the v1 loader. Compare these with that project's renders, which use direct Blinn-Phong shading: here every surface is lit by global illumination.

| | | |
|:-:|:-:|:-:|
| ![](pngs/08_antialiased.json.png) | ![](pngs/09_refractions.json.png) | ![](pngs/10_multithreaded.json.png) |

## Project structure

```
src/
├── main.cpp                 # Scene definitions and the render loop
├── pathtrace.h              # Shared constants, RNG and common includes
├── math/                    # vec3, ray, color, interval
├── hittables/
│   ├── hittable.h           # hit_record, hittable interface, translate/rotate_y instancing
│   ├── hittable_list.h
│   ├── aabb.h, bvh.h        # Bounding volume hierarchy
│   └── shapes/              # sphere, plane, quad, triangle, disk
├── surfaces/
│   ├── material.h           # lambertian, metal, dielectric, diffuse_light
│   └── texture.h            # solid, checker, image textures
└── pipeline/
    ├── camera.h             # Ray generation, stratified sampling, ray_color
    ├── scene.h              # Scene container and JSON loaders (v1 + v2)
    ├── render.h             # Multithreaded renderer and progress display
    └── image.h              # Framebuffer and PPM writer
input/                       # JSON scene files and texture images
pngs/                        # Rendered showcase images
```

## Building and running

Requirements: CMake 4.0+ and a C++17 compiler (developed with GCC / MinGW-w64). JsonCpp and `stb_image` are vendored in [`include/`](include), so there are no other dependencies.

```sh
cd p03_pathtrace
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/p03_pathtrace
```

Run the program from the `p03_pathtrace` directory: scene paths are relative to it. Renders are written as `.ppm` files to `output/`. That folder is not tracked; the showcase images in [`pngs/`](pngs) are converted from it.

To choose which scenes to render, edit the `scenes[]` array in [`src/main.cpp`](src/main.cpp). Built-in scenes are functions such as `cornell_box()`. JSON scenes are loaded with `scene("./input/neon_room.json", 2)`, where the second argument is the schema version.

### Example JSON scene (v2)

```json
{
  "name": "example",
  "camera": {
    "aspect_ratio": 1.777778, "image_width": 800,
    "samples_per_pixel": 1000, "max_depth": 50,
    "vfov": 40,
    "look_from": {"x": 0, "y": 2, "z": 8},
    "look_at":   {"x": 0, "y": 1, "z": 0}
  },
  "background": {"r": 0.7, "g": 0.8, "b": 1.0},
  "materials": {
    "ground": {"type": "checker_texture", "scale": 0.5, "color1": "#333333", "color2": "white"},
    "glass":  {"type": "dielectric", "refraction_index": 1.5},
    "light":  {"type": "diffuse_light", "emit": {"r": 8, "g": 8, "b": 8}}
  },
  "surfaces": [
    {"shape": "quad", "q": {"x": -5, "y": 0, "z": -5}, "u": {"x": 10, "y": 0, "z": 0}, "v": {"x": 0, "y": 0, "z": 10}, "material": "ground"},
    {"shape": "sphere", "center": {"x": 0, "y": 1, "z": 0}, "radius": 1, "material": "glass"},
    {"shape": "disk", "center": {"x": 0, "y": 5, "z": 0}, "radius": 1.5, "u": {"x": 1, "y": 0, "z": 0}, "v": {"x": 0, "y": 0, "z": 1}, "material": "light"}
  ],
  "bvh": true
}
```

## Possible next steps

- Importance sampling and light sampling (PDFs and mixture densities, from *The Rest of Your Life*) to cut noise in scenes lit by small lights
- Participating media (fog and smoke) and Perlin noise textures
- Triangle mesh loading (OBJ) to render real models
- Tile-based work scheduling and PNG/EXR output
