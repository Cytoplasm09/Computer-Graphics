module colors

import regex

/********************************************************************************
 * a bunch of predefined colors
 * NOTE: could define them as consts, but then must fully qualify using them
 *       outside the module (ex: `gfx.black`), where here we can use type
 *       aliases that are more descriptive (ex: `Color.black()`)
 *******************************************************************************/

const re_hex := regex.regex_opt(r'#([0-9a-fA-F]{2})([0-9a-fA-F]{2})([0-9a-fA-F]{2})')!
const re_rgb := regex.regex_opt(r'rgb\((\d+),(\d+),(\d+)\)')!
const re_hsl := regex.regex_opt(r'hsl\((\d+\.?\d*),(\d+\.?\d*),(\d+\.?\d*)\)')!

// constructor that returns `Color` if given in `#RRGGBB` hex values.
pub fn Color.from_hex_string(name string) ?Color {
    mut re := re_hex
    st, _ := re.match_string(name)
    if st == -1 { return none }
    group_list := re.get_group_list()
    r := '0x${name[group_list[0].start..group_list[0].end]}'.int()
    g := '0x${name[group_list[1].start..group_list[1].end]}'.int()
    b := '0x${name[group_list[2].start..group_list[2].end]}'.int()
    return Color.from_int( r, g, b )
}

// constructor that returns `Color` if given in `rgb(red, green, blue)`
// where each channel is int in [0,255].
pub fn Color.from_rgb_string(name string) ?Color {
    name_ := name.replace(' ','')
    mut re := re_rgb
    st, _ := re.match_string(name_)
    if st == -1 { return none }
    group_list := re.get_group_list()
    r := name_[group_list[0].start..group_list[0].end].int()
    g := name_[group_list[1].start..group_list[1].end].int()
    b := name_[group_list[2].start..group_list[2].end].int()
    return Color.from_int( r, g, b )
}

// constructor that returns `Color` if given in `hsl(hue, saturation, lightness)`
// where hue in [0,360), saturation in [0,1], and lightness in [0,1].
pub fn Color.from_hsl_string(name string) ?Color {
    name_ := name.replace(' ', '')
    mut re := re_hsl
    st, _ := re.match_string(name_)
    if st == -1 { return none }
    group_list := re.get_group_list()
    h := name_[group_list[0].start..group_list[0].end].f64()
    s := name_[group_list[1].start..group_list[1].end].f64()
    l := name_[group_list[2].start..group_list[2].end].f64()
    return Color.from_hsl( h, s, l )
}

// constructor that creates a `Color`
// by name (ex: `black`, `tu_purple`),
// by hex values (`#RRGGBB`),
// by rgb function (`rgb(red, green, blue)`),
// or by hsl function (`hsl(hue, saturation, lightness)`).
pub fn Color.from_name(name string) ?Color {
    // handle "#RRGGBB" as hex values
    hex_color := Color.from_hex_string(name)
    if hex_color != none { return hex_color }

    // handle "rgb(red, green, blue)" where each are int in [0,255]
    rgb_color := Color.from_rgb_string(name)
    if rgb_color != none { return rgb_color }

    // handle "hsl(hue, saturation, lightness)" where hue in [0,360), sat in [0,1], light in [0,1]
    hsl_color := Color.from_hsl_string(name)
    if hsl_color != none { return hsl_color }

    // handle named color
    match name {
        'red'     { return Color.red()     }
        'yellow'  { return Color.yellow()  }
        'green'   { return Color.green()   }
        'cyan'    { return Color.cyan()    }
        'blue'    { return Color.blue()    }
        'magenta' { return Color.magenta() }
        'brown'   { return Color.brown()   }

        'black'     { return Color.black()     }
        'gray'      { return Color.gray()      }
        'midgray'   { return Color.midgray()   }
        'lightgray' { return Color.lightgray() }
        'white'     { return Color.white()     }

        'desat_red'   { return Color.desat_red()   }
        'desat_green' { return Color.desat_green() }

        'tu_purple' { return Color.tu_purple() }
        'tu_gold'   { return Color.tu_gold()   }
        'tu_iron'   { return Color.tu_iron()   }
        'tu_night'  { return Color.tu_night()  }
        'tu_plunge' { return Color.tu_plunge() }
        'tu_sunset' { return Color.tu_sunset() }

        else { return none }
    }
}

// constructor that creates a `Color`
// by name (ex: `black`, `tu_purple`),
// by hex values (`#RRGGBB`),
// by rgb function (`rgb(red, green, blue)`),
// or by hsl function (`hsl(hue, saturation, lightness)`).
pub fn Color.from_name_fallback(name string, fallback Color) Color {
    return Color.from_name(name) or { fallback }
}

// standard black `Color` <span style="background-color:rgb(0,0,0);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.black() Color { return Color{ r:0.0, g:0.0, b:0.0 } }
// standard white `Color` <span style="background-color:rgb(255,255,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.white() Color { return Color{ r:1.0, g:1.0, b:1.0 } }
// standard red `Color` <span style="background-color:rgb(255,0,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.red() Color { return Color{ r:1.0, g:0.0, b:0.0 } }
// standard yellow `Color` <span style="background-color:rgb(255,255,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.yellow() Color { return Color{ r:1.0, g:1.0, b:0.0 } }
// standard green `Color` <span style="background-color:rgb(0,255,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.green() Color { return Color{ r:0.0, g:1.0, b:0.0 } }
// standard cyan `Color` <span style="background-color:rgb(0,255,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.cyan() Color { return Color{ r:0.0, g:1.0, b:1.0 } }
// standard blue `Color` <span style="background-color:rgb(0,0,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.blue() Color { return Color{ r:0.0, g:0.0, b:1.0 } }
// standard magenta `Color` <span style="background-color:rgb(255,0,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.magenta() Color { return Color{ r:1.0, g:0.0, b:1.0 } }
// standard brown `Color` <span style="background-color:rgb(179,128,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.brown() Color { return Color{ r:0.7, g:0.5, b:0.0 } }
// standard gray `Color` <span style="background-color:rgb(51,51,51);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.gray() Color { return Color{ r:0.2, g:0.2, b:0.2 } }
// standard mid-gray `Color` <span style="background-color:rgb(128,128,128);border:1px solid black;outline:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.midgray() Color { return Color{ r:0.5, g:0.5, b:0.5 } }
// standard light-gray `Color` <span style="background-color:rgb(179,179,179);border:1px solid black;outline:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.lightgray() Color { return Color{ r:0.7, g:0.7, b:0.7 } }
// desaturated red `Color` <span style="background-color:rgb(255,179,179);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.desat_red() Color { return Color{ r:1.0, g:0.7, b:0.7 } }
// desaturated green `Color` <span style="background-color:rgb(179,255,179);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.desat_green() Color { return Color{ r:0.7, g:1.0, b:0.7 } }
// Taylor Purple `Color` <span style="background-color:rgb(82,45,114);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_purple() Color { return Color.from_int(82,45,114) }
// Taylor Legacy Gold `Color` <span style="background-color:rgb(193,160,39);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_gold() Color { return Color.from_int(193,160,39) }
// Taylor Sharpening Iron (gray) `Color` <span style="background-color:rgb(178,180,190);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_iron() Color { return Color.from_int(178,180,190) }
// Taylor Silent Night `Color` <span style="background-color:rgb(27,54,95);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_night() Color { return Color.from_int(27,54,95) }
// Taylor Community Plunge `Color` <span style="background-color:rgb(0,175,206);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_plunge() Color { return Color.from_int(0,175,206) }
// Taylor Indiana Sunset `Color` <span style="background-color:rgb(222,79,61);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color.tu_sunset() Color { return Color.from_int(222,79,61) }

// standard, fully opaque black `Color4` <span style="background-color:rgb(0,0,0);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.black() Color4 { return Color4{ r:0.0, g:0.0, b:0.0, a:1.0 } }
// standard, fully opaque white `Color4` <span style="background-color:rgb(255,255,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.white() Color4 { return Color4{ r:1.0, g:1.0, b:1.0, a:1.0 } }
// standard, fully opaque red `Color4` <span style="background-color:rgb(255,0,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.red() Color4 { return Color4{ r:1.0, g:0.0, b:0.0, a:1.0 } }
// standard, fully opaque yellow `Color4` <span style="background-color:rgb(255,255,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.yellow() Color4 { return Color4{ r:1.0, g:1.0, b:0.0, a:1.0 } }
// standard, fully opaque green `Color4` <span style="background-color:rgb(0,255,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.green() Color4 { return Color4{ r:0.0, g:1.0, b:0.0, a:1.0 } }
// standard, fully opaque cyan `Color4` <span style="background-color:rgb(0,255,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.cyan() Color4 { return Color4{ r:0.0, g:1.0, b:1.0, a:1.0 } }
// standard, fully opaque blue `Color4` <span style="background-color:rgb(0,0,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.blue() Color4 { return Color4{ r:0.0, g:0.0, b:1.0, a:1.0 } }
// standard, fully opaque magenta `Color4` <span style="background-color:rgb(255,0,255);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.magenta() Color4 { return Color4{ r:1.0, g:0.0, b:1.0, a:1.0 } }
// standard, fully opaque brown `Color4` <span style="background-color:rgb(179,128,0);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.brown()  Color4 { return Color4{ r:0.7, g:0.5, b:0.0, a:1.0 } }
// standard, fully opaque gray `Color4` <span style="background-color:rgb(51,51,51);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.gray() Color4 { return Color4{ r:0.2, g:0.2, b:0.2, a:1.0 } }
// fully transparent `Color4` <span style="background-color:transparent;border:1px solid black;outline:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.transparent() Color4 { return Color4{ r:0.0, g:0.0, b:0.0, a:0.0 } }
// Taylor Purple `Color4` <span style="background-color:rgb(82,45,114);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_purple() Color4 { return Color4.from_int(82,45,114,255) }
// Taylor Legacy Gold `Color4` <span style="background-color:rgb(193,160,39);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_gold() Color4 { return Color4.from_int(193,160,39,255) }
// Taylor Sharpening Iron (gray) `Color4` <span style="background-color:rgb(178,180,190);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_iron() Color4 { return Color4.from_int(178,180,190,255) }
// Taylor Silent Night `Color4` <span style="background-color:rgb(27,54,95);border:1px solid white;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_night() Color4 { return Color4.from_int(27,54,95,255) }
// Taylor Community Plunge `Color4` <span style="background-color:rgb(0,175,206);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_plunge() Color4 { return Color4.from_int(0,175,206,255) }
// Taylor Indiana Sunset `Color4` <span style="background-color:rgb(222,79,61);border:1px solid black;display:inline-block;width:1em;height:1em;vertical-align:middle;"></span>
pub fn Color4.tu_sunset() Color4 { return Color4.from_int(222,79,61,255) }


