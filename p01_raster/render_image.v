module main

import gfx.images { Image }


// alias for function type that rasterizes something on the Image
type Rasterizer = fn (mut Image)


// creates an image, calls each of the passed rasterizer functions, then returns final image
fn render_image(rasterizers []Rasterizer) Image {
    mut image := Image.new(size)
    for rasterizer in rasterizers {
        rasterizer(mut image)
    }
    return image
}

