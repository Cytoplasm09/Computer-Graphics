import gg
import os
import cli
import json
import time
import math

enum Cycle {
    wrap
    bounce
}

struct AnimatorData {
mut:
    title      string                                   // window title
    size       []int    = [ 512, 512 ]                  // window size
    background []u8     = [ u8(255), u8(0), u8(255) ]   // window background color (for transparent colors)
    framerate  int      = 30                            // framerate (fps) of animation
    cycle      Cycle    = .wrap                         // cycling option
    filenames  []string = []                            // filenames of PNG images

    // internal, not part of json
    image_inds []int        // cache indices for images
    start      time.Time    // timestamp when program started
    indices    int
    index      int
    index_dir  int
    paused     bool
}

struct App {
mut:
    start time.Time
    gg    &gg.Context = unsafe { nil }

    anim AnimatorData
    framerate  int
    wrap       bool
    image_inds []int
}

fn main() {
    mut app_cli := cli.Command{
        name: 'animator'
        description: 'A simple animator tool'
        version: '0.0.1'
        execute: run_animator
    }

    app_cli.add_flag(cli.Flag{
        flag: cli.FlagType.string
        name: 'title'
        abbrev: 't'
        description: 'Title of window'
        default_value: ['']
    })
    app_cli.add_flag(cli.Flag{
        flag: cli.FlagType.string
        name: 'size'
        abbrev: 's'
        description: 'Size of window.\nDefault: 512x512'
        default_value: ['512x512']
    })
    app_cli.add_flag(cli.Flag{
        flag: cli.FlagType.string
        name: 'background'
        abbrev: 'b'
        description: 'Background of window (when images are transparent).\nDefault: 255,0,255'
        default_value: ['255,0,255']
    })
    app_cli.add_flag(cli.Flag{
        flag: cli.FlagType.int
        name: 'framerate'
        abbrev: 'f'
        description: 'Framerate of playback.\nDefault: 30'
        default_value: ['30']
    })
    app_cli.add_flag(cli.Flag{
        flag: cli.FlagType.string
        name: 'cycle'
        abbrev: 'c'
        description: 'Cycle type of playback, either wrap or bounce.\nDefault: wrap'
        default_value: ['wrap']
    })
    app_cli.setup()
    app_cli.parse(os.args)
}

fn run_animator(cmd cli.Command)! {
    mut anim := AnimatorData{}

    anim.title = cmd.flags.get_string('title')!
    wh := cmd.flags.get_string('size')!.split("x")
    anim.size  = [wh[0].int(), wh[1].int()]
    rgb := cmd.flags.get_string('background')!.split(',')
    anim.background = [rgb[0].u8(), rgb[1].u8(), rgb[2].u8()]
    anim.framerate = cmd.flags.get_int('framerate')!
    match cmd.flags.get_string('cycle')! {
        "wrap" {
            anim.cycle = .wrap
        }
        "bounce" {
            anim.cycle = .bounce
        }
        else {
            eprintln('Error: --cycle must be wrap or bounce')
            exit(1)
        }
    }
    for arg in cmd.args {
        match os.file_ext(arg) {
            '.json' {
                data := os.read_file(arg)!
                anim = json.decode(AnimatorData, data)!
            }
            '.png' {
                anim.filenames << arg
            }
            '.jpg' {
                anim.filenames << arg
            }
            else {
                eprintln('Error: unexpected arg ${arg}')
                exit(1)
            }
        }
    }
    // validate correct arguments
    if anim.filenames.len == 0 {
        eprintln('Error: no PNGs specified')
        exit(1)
    }
    if anim.framerate <= 0 {
        eprintln('Error: invalid framerate (${anim.framerate} <= 0)')
        exit(1)
    }
    if anim.background.len != 3 {
        eprintln('Error: invalid background color (${anim.background}.len != 3)')
        exit(1)
    }
    if anim.size.len != 2 || anim.size[0] <= 0 || anim.size[1] <= 0 {
        eprintln('Error: invalid window size (${anim.size})')
        exit(1)
    }

    //mut anim := get_animator_data() or {panic('no animator data')}

    mut app := &App{}
    app.gg = gg.new_context(
        bg_color: gg.rgb(anim.background[0], anim.background[1], anim.background[2])
        width: anim.size[0]
        height: anim.size[1]
        create_window: true
        window_title: if anim.title == '' { 'Animator' } else { 'Animator: ${anim.title}' }
        frame_fn: frame
        event_fn: on_event
        user_data: app
    )

    // must create gg Context _before_ we start loading images!
    for path in anim.filenames {
        image := app.gg.create_image(path) or {
            println('Error: cannot load image ${path}')
            exit(1)
        }
        anim.image_inds << app.gg.cache_image(image)
    }

    anim.indices = anim.image_inds.len
    anim.start = time.now()
    anim.index_dir = 1

    app.anim = anim
    app.gg.run()
}

fn get_index(mut anim AnimatorData) int {
    indices := anim.indices

    if indices == 1 { return 0 }

    if anim.paused {
        return anim.index
    }

    delta_time := (time.now() - anim.start).seconds()
    delta_index := int(anim.framerate * delta_time)
    if delta_index == 0 {
        return anim.index
    }
    anim.start = time.now()

    match anim.cycle {
        .wrap {
            anim.index = ((anim.index + delta_index * anim.index_dir) % indices + indices) % indices
        }
        .bounce {
            anim.index = anim.index + delta_index * anim.index_dir
            for !(anim.index >= 0 && anim.index < indices) {
                if anim.index >= indices {
                    anim.index_dir = -1
                    anim.index = (indices - 1) - (anim.index - indices)
                }
                if anim.index < 0 {
                    anim.index_dir = 1
                    anim.index = -anim.index
                }
            }
        }
    }

    return anim.index % indices
}

fn get_gg_image_index(mut anim AnimatorData) int {
    return anim.image_inds[get_index(mut anim)]
}

fn frame(mut app App) {
    index := get_gg_image_index(mut app.anim)
    image := app.gg.get_cached_image_by_idx(index)

    app.gg.begin()
    app.gg.draw_image(0, 0, image.width, image.height, image)
    app.gg.end()
}

fn on_event(event &gg.Event, mut app App) {
    if event.typ == .key_down {
        match event.key_code {
            .escape {
                app.gg.quit()
            }
            .space {
                app.anim.paused = !app.anim.paused
                app.anim.start = time.now()
            }
            .left {
                app.anim.index = math.max(0, app.anim.index - 1)
            }
            .right {
                app.anim.index = math.min(app.anim.indices - 1, app.anim.index + 1)
            }
            else {}
        }
    }
}
