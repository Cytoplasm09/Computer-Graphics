module main

import gfx.maths { Size2i }

/*********************************************************
 * constants for this project
 * note: do not adjust any of these
 ********************************************************/

const size       = Size2i.new(512, 512)             // size of images to generate
const all_steps  = [8, 16, 256]!                    // gradient step sizes to generate
const blends     = [0.00, 0.25, 0.50, 0.75, 1.00]!  // blend values to generate

