module main

import os
import gfx.utils

fn main() {
    // Make sure images folder exists, because this is where all
    // generated images will be saved
    if !os.exists(utils.get_output("")) {
        os.mkdir(utils.get_output("")) or { panic(err) }
    }

    // Render specific scene files passed as command line arguments or render all scenes under scenes/
    filenames := if os.args.len > 1 { os.args[1..] } else { os.glob(utils.get_input("*.json"))! }
    for path in filenames {
        _, filename, _ := os.split_path(path)

        println('Rendering ${filename}...')
        scene := Scene.load(path)!                                  // load scene
        image := raytrace_image(scene)                              // raytrace scene
        image.save_png(utils.get_output('${filename}.png'))         // save image
    }

    println('Done!')
}
