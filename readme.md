# Computer Graphics

Rendering software written from first principles: a physically based **path tracer in C++**, plus a ray tracer, a rasterizer and an image compositing toolkit in [V](https://vlang.io/).

<p align="center">
  <img src="p03_pathtrace/pngs/final_scene.png" width="32%">
  <img src="p03_pathtrace/pngs/cornell_box.png" width="32%">
  <img src="p03_pathtrace/pngs/floating_pyramids.png" width="32%">
</p>

## Featured: [Path Tracer](p03_pathtrace) (C++)

A multithreaded Monte Carlo path tracer that renders global illumination, area lights, glass, metals, textures, depth of field and motion blur.

- Built on the techniques from the *Ray Tracing in One Weekend* series, with my own rendering pipeline, threading model and scene format
- **Multithreaded rendering** with per-thread framebuffers and a live terminal progress display for each thread
- **BVH acceleration** for fast ray–scene intersection
- **JSON scene loader** with named materials and several primitive types. It can also import scenes from my earlier ray tracer.
- **Extensible primitives:** quads, triangles and disks share one `plane` base class

**[→ Read more and see the gallery](p03_pathtrace)**

## Other projects (V)

| Project | What it does |
|---|---|
| [Ray Tracer](p02_raytrace) | Whitted-style ray tracer: Blinn-Phong shading, shadows, recursive reflections, refraction with Fresnel blending, antialiasing, and multithreading with three work-partitioning strategies benchmarked against each other. |
| [Rasterizer](p01_raster) | Bresenham line drawing in all octants, midpoint circles, regular polygons, filled triangles with color interpolation, recursive fractal trees, and a vector-file loader. |
| [Image Compositing](p00_image) | Gradients, alpha *over*/blend/difference compositing, chroma keying, and compositing images of different sizes at arbitrary offsets. |
| [Image fundamentals](a00_images) / [Linear algebra](a01_linearalgebra) | Worked problems on image storage, gamma, premultiplied alpha, coordinate frames and surface parameterization. |

## Repository layout

```
p03_pathtrace/   C++ path tracer (standalone CMake project)
p02_raytrace/    Ray tracer (V)
p01_raster/      Rasterizer (V)
p00_image/       Image compositing (V)
a00_images/      Worked problems: images, gamma, compositing
a01_linearalgebra/  Worked problems: vectors, frames, surfaces
gfx/             Support library for the V projects (image I/O, colors, vector math)
```

## Running

**Path tracer:** see the [build instructions](p03_pathtrace#building-and-running).

**V projects:** install [V](https://github.com/vlang/v), then run a project from the repository root, for example:

```sh
v run p02_raytrace
```

Each project reads from its `input/` folder and writes images to its `output/` folder. If a project crashes while saving PNGs, run it with V's garbage collector off: `v -gc none run p00_image`.

## Acknowledgments

These projects began in a university computer graphics course. The `gfx` support module and the starter scaffolding for the V projects were provided by the instructor, Dr. Jon Denning. The path tracer is a standalone project I designed and built myself, following Peter Shirley, Trevor David Black and Steve Hollasch's [*Ray Tracing in One Weekend*](https://raytracing.github.io/) series.
