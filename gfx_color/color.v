module gfx_color

import math
import gfx_maths

// `Color` is a struct that stores the red, green, and blue intensities of a pixel.
// Normally, intensities are in [0, 1] range, but outside values are accepted even if they do not make sense.
pub struct Color {
pub mut:
    r f64
    g f64
    b f64
}

// `Color4` is a struct that stores the red, green, and blue intensities and alpha value of a pixel.
// Normally, intensity values for red, green, and blue are in [0, 1] range, but outside values are accepted even if they do not make sense.
// Alpha values only make sense in [0, 1] range, where 0 means fully transparent and 1 means fully opaque.
pub struct Color4 {
pub mut:
    r f64
    g f64
    b f64
    a f64 = 1.0
}

// `Color_u8` is a struct that stores the red, green, and blue intensities of a pixel as `u8`.
// This struct is used to load/save images.
pub struct Color_u8 {
pub mut:
    r u8
    g u8
    b u8
}

// `Color4_u8` is a struct that stores the red, green, blue, and alpha intensities of a pixel as `u8`.
// This struct is used to load/save images.
pub struct Color4_u8 {
pub mut:
    r u8
    g u8
    b u8
    a u8 = 255
}


/*************************************************
 * constructors
 ************************************************/

// constructor for RGB `Color`, where each channel is [0, 1] (`f64`).
// see `Color.from_u8` and `Color.from_int` if `u8` or `int` values (respectively) are needed instead.
// NOTE: channel values outside [0, 1] are accepted, but they might not make sense.
pub fn Color.new(rgb ...f64) Color {
    if rgb.len == 1 || rgb.len == 2 { return Color{ rgb[0], rgb[0], rgb[0] } }
    return Color{ r:rgb[0], g:rgb[1], b:rgb[2] }
}

// constructor for RGBA `Color4`, where each channel is [0, 1]
// see `Color4.from_u8` and `Color4.from_int` if `u8` or `int` values (respectively) are needed instead.
// NOTE: channel values outside [0, 1] are accepted, but they might not make sense.
pub fn Color4.new(rgba ...f64) Color4 {
    if rgba.len == 1 || rgba.len == 2 { return Color4{ r:rgba[0], g:rgba[0], b:rgba[0], a:1.0 } }
    if rgba.len == 3 { return Color4{ r:rgba[0], g:rgba[1], b:rgba[2], a:1.0 } }
    return Color4{ r:rgba[0], g:rgba[1], b:rgba[2], a:rgba[3] }
}

// constructor for RGB `Color`, where each channel is [0, 255] (`u8`) and converted to [0, 1] by dividing by 255.
pub fn Color.from_u8(rgb ...u8) Color {
    return Color{
        r:f64(rgb[0]) / 255.0
        g:f64(rgb[1]) / 255.0
        b:f64(rgb[2]) / 255.0
    }
}

// constructor for RGB `Color`, where each channel is [0, 255] (`int`) and converted to [0, 1] by dividing by 255.
// NOTE: channel values outside [0, 255] are accepted, but they might not make sense.
pub fn Color.from_int(rgb ...int) Color {
    return Color{
        r:f64(rgb[0]) / 255.0
        g:f64(rgb[1]) / 255.0
        b:f64(rgb[2]) / 255.0
    }
}

// constructor for RGB `Color`, where each channel is [0, 1] (`f64`).  (same as `Color.new`)
// NOTE: channel values outside [0, 1] are accepted, but they might not make sense.
pub fn Color.from_f64(rgb ...f64) Color {
    return Color.new(...rgb)
}

// constructor for `Color`, but the values are specified as `hue`, `saturation`, and `lightness` (HSL).
// NOTE: the `hue` channel is expected to be [0, 360), `saturation` to be [0, 1], and `lightness` [0, 1].
pub fn Color.from_hsl(hue f64, saturation f64, lightness f64) Color {
    c := (1.0 - math.abs(2.0 * lightness - 1.0)) * saturation
    x := c * (1.0 - math.abs(math.fmod(hue / 60.0, 2) - 1.0))
    m := lightness - c / 2.0

    if      hue <  60 { return Color{ r:c+m, g:x+m, b:0+m } }
    else if hue < 120 { return Color{ r:x+m, g:c+m, b:0+m } }
    else if hue < 180 { return Color{ r:0+m, g:c+m, b:x+m } }
    else if hue < 240 { return Color{ r:0+m, g:x+m, b:c+m } }
    else if hue < 300 { return Color{ r:x+m, g:0+m, b:c+m } }
    else              { return Color{ r:c+m, g:0+m, b:x+m } }
}

// constructor for `Color4`, but the values are specified as `hue`, `saturation`, `lightness`, and `alpha` (HSLA).
// NOTE: the `hue` channel is expected to be [0, 360), `saturation` to be [0, 1], `lightness` [0, 1], and `alpha` [0, 1].
pub fn Color4.from_hsla(hue f64, saturation f64, lightness f64, alpha f64) Color4 {
    c := (1.0 - math.abs(2.0 * lightness - 1.0)) * saturation
    x := c * (1.0 - math.abs(math.fmod(hue / 60.0, 2) - 1.0))
    m := lightness - c / 2.0

    if      hue <  60 { return Color4{ r:c+m, g:x+m, b:0+m, a:alpha } }
    else if hue < 120 { return Color4{ r:x+m, g:c+m, b:0+m, a:alpha } }
    else if hue < 180 { return Color4{ r:0+m, g:c+m, b:x+m, a:alpha } }
    else if hue < 240 { return Color4{ r:0+m, g:x+m, b:c+m, a:alpha } }
    else if hue < 300 { return Color4{ r:x+m, g:0+m, b:c+m, a:alpha } }
    else              { return Color4{ r:c+m, g:0+m, b:x+m, a:alpha } }
}

// constructor for RGBA `Color4`, where each channel is [0, 255] (`u8`) and converted to [0, 1] by dividing by 255.
pub fn Color4.from_u8(rgba ...u8) Color4 {
    return Color4{
        r:f64(rgba[0]) / 255.0
        g:f64(rgba[1]) / 255.0
        b:f64(rgba[2]) / 255.0
        a:if rgba.len == 4 { f64(rgba[3]) / 255.0 } else { 1.0 }
    }
}

// constructor for RGBA `Color4`, where each channel is [0, 255] (`int`) and converted to [0, 1] by dividing by 255.
pub fn Color4.from_int(rgba ...int) Color4 {
    return Color4{
        r:f64(rgba[0]) / 255.0
        g:f64(rgba[1]) / 255.0
        b:f64(rgba[2]) / 255.0
        a:if rgba.len == 4 { f64(rgba[3]) / 255.0 } else { 1.0 }
    }
}

// constructor for RGBA `Color4`, where each channel is [0, 1] (`f64`).  (same as `Color4.new`)
// NOTE: channel values outside [0, 1] are accepted, but they might not make sense.
pub fn Color4.from_f64(rgba ...f64) Color4 {
    return Color4.new(...rgba)
}


/**************************************
 * printing methods
 *************************************/

// string repr  of `Color`
pub fn (c Color) str() string {
    return 'Color{ $c.r, $c.g, $c.b }'
}

// string repr  of `Color4`
pub fn (c Color4) str() string {
    return 'Color4{ $c.r, $c.g, $c.b, $c.a }'
}



/**************************************
 * conversion methods
 *************************************/

// converts `Color` to `Color_u8`
pub fn (c Color) as_color_u8(max f64) Color_u8 {
    return Color_u8{
        u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
    }
}

// converts `Color4` to `Color_u8` (ignoring and dropping alpha)
pub fn (c Color4) as_color_u8(max f64) Color_u8 {
    return Color_u8{
        u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
    }
}

// converts `Color` to `Color4_u8` (fully opaque)
pub fn (c Color) as_color4_u8(max f64) Color4_u8 {
    return Color4_u8{
        u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
        255
    }
}

// converts `Color4` to `Color4_u8`
pub fn (c Color4) as_color4_u8(max f64) Color4_u8 {
    return Color4_u8{
        u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
        u8(255.999 * math.clamp(c.a, 0.0, 1.0))
    }
}

// converts `Color_u8` to `Color`
pub fn (c Color_u8) as_color() Color {
    return Color{
        f64(c.r) / 255.0
        f64(c.g) / 255.0
        f64(c.b) / 255.0
    }
}

// converts `Color4_u8` to `Color4`
pub fn (c Color4_u8) as_color4() Color4 {
    return Color4{
        f64(c.r) / 255.0
        f64(c.g) / 255.0
        f64(c.b) / 255.0
        f64(c.a) / 255.0
    }
}

// converts `Color` to `Color4` (fully opaque)
pub fn (c Color) as_color4() Color4 {
    return Color4{ c.r, c.g, c.b, 1.0 }
}

// converts `Color4` to `Color` (ignoring and dropping alpha)
pub fn (c Color4) as_color() Color {
    return Color{ c.r, c.g, c.b }
}


// get red channel as `u8` (with scaling and clamping)
pub fn (c Color) r_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
}
// get green channel as `u8` (with scaling and clamping)
pub fn (c Color) g_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
}
// get blue channel as `u8` (with scaling and clamping)
pub fn (c Color) b_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
}
// get red,green,blue channels as `u8`s (with scaling and clamping)
pub fn (c Color) rgb_u8(max f64) []u8 {
    return [ c.r_u8(max), c.g_u8(max), c.b_u8(max) ]
}

// get red channel as `u8` (with scaling and clamping)
pub fn (c Color4) r_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.r / max, 0.0, 1.0))
}
// get green channel as `u8` (with scaling and clamping)
pub fn (c Color4) g_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.g / max, 0.0, 1.0))
}
// get blue channel as `u8` (with scaling and clamping)
pub fn (c Color4) b_u8(max f64) u8 {
    return u8(255.999 * math.clamp(c.b / max, 0.0, 1.0))
}
// get alpha channel as `u8` (with scaling and clamping)
pub fn (c Color4) a_u8() u8 {
    return u8(255.999 * math.clamp(c.a, 0.0, 1.0))
}
// get red,green,blue channels as `u8`s (with scaling and clamping)
pub fn (c Color4) rgb_u8(max f64) []u8 {
    return [ c.r_u8(max), c.g_u8(max), c.b_u8(max) ]
}
// get red,green,blue,alpha channels as `u8`s (with scaling and clamping)
pub fn (c Color4) rgba_u8(max f64) []u8 {
    return [ c.r_u8(max), c.g_u8(max), c.b_u8(max), c.a_u8() ]
}

// get hue of `Color` in [0,360)
pub fn (c Color) hue() f64 {
    max := gfx_maths.max3(c.r, c.g, c.b)
    min := gfx_maths.min3(c.r, c.g, c.b)
    delta := max - min
    if delta == 0 { return 0 }
    if max == c.r { return 60 * math.fmod((c.g - c.b) / delta, 6) }
    if max == c.g { return 60 * ((c.b - c.r) / delta + 2) }
                    return 60 * ((c.r - c.g) / delta + 4)
}
// get saturation of `Color` in [0,1]
pub fn (c Color) saturation() f64 {
    max := gfx_maths.max3(c.r, c.g, c.b)
    min := gfx_maths.min3(c.r, c.g, c.b)
    delta := max - min
    if delta == 0 { return 0 }
    return delta / (1.0 - math.abs(2.0 * c.lightness() - 1.0))
}
// get lightness of `Color` in [0,1]
pub fn (c Color) lightness() f64 {
    return 0.5 * (gfx_maths.max3(c.r, c.g, c.b) + gfx_maths.min3(c.r, c.g, c.b))
}
// get hue,saturation,lightness of `Color`
pub fn (c Color) hsl() (f64, f64, f64) {
    return c.hue(), c.saturation(), c.lightness()
}

// get hue of `Color4` in [0,360)
// NOTE: ignoring and dropping alpha
pub fn (c Color4) hue() f64 {
    max := gfx_maths.max3(c.r, c.g, c.b)
    min := gfx_maths.min3(c.r, c.g, c.b)
    delta := max - min
    if delta == 0 { return 0 }
    if max == c.r { return 60 * math.fmod((c.g - c.b) / delta, 6) }
    if max == c.g { return 60 * ((c.b - c.r) / delta + 2) }
                    return 60 * ((c.r - c.g) / delta + 4)
}
// get saturation of `Color4` in [0,1]
// NOTE: ignoring and dropping alpha
pub fn (c Color4) saturation() f64 {
    max := gfx_maths.max3(c.r, c.g, c.b)
    min := gfx_maths.min3(c.r, c.g, c.b)
    delta := max - min
    if delta == 0 { return 0 }
    return delta / (1.0 - math.abs(2.0 * c.lightness() - 1.0))
}
// get lightness of `Color4` in [0,1]
// NOTE: ignoring and dropping alpha
pub fn (c Color4) lightness() f64 {
    return 0.5 * (gfx_maths.max3(c.r, c.g, c.b) + gfx_maths.min3(c.r, c.g, c.b))
}

// get hue,saturation,lightness of `Color4`
// NOTE: ignoring and dropping alpha
pub fn (c Color4) hsl() (f64, f64, f64) {
    return c.hue(), c.saturation(), c.lightness()
}
// get hue,saturation,lightness,alpha of `Color4`
pub fn (c Color4) hsla() (f64, f64, f64, f64) {
    return c.hue(), c.saturation(), c.lightness(), c.a
}


/**************************************
 * arithmetic methods
 *************************************/

// scales `Color` by factor `s`
pub fn (c Color) scale(s f64) Color {
    return Color{ c.r * s, c.g * s, c.b * s }
}
// modifies `Color` by scaling by factor `s`
pub fn (mut c Color) scale_in(s f64) Color {
    c.r *= s
    c.g *= s
    c.b *= s
    return c
}

// sum of two `Color`s
pub fn (a Color) add(b Color) Color {
    return Color{ a.r + b.r, a.g + b.g, a.b + b.b }
}
// modifies `Color` by adding in another
pub fn (mut a Color) add_in(b Color) Color {
    a.r += b.r
    a.g += b.g
    a.b += b.b
    return a
}
// sum of two `Color`s
pub fn (a Color) + (b Color) Color {
    return Color{ a.r + b.r, a.g + b.g, a.b + b.b }
}

// product of two `Color`s
pub fn (a Color) mult(b Color) Color {
    return Color{ a.r * b.r, a.g * b.g, a.b * b.b }
}
// modifier `Color` by multiplying by another
pub fn (mut a Color) mult_in(b Color) Color {
    a.r *= b.r
    a.g *= b.g
    a.b *= b.b
    return a
}
// product of two `Color`s
pub fn (a Color) * (b Color) Color {
    return Color{ a.r * b.r, a.g * b.g, a.b * b.b }
}

// interpolates between two `Color`s by `f` factor
// NOTE: `f=0` means fully first `Color`, `f=1` means fully second, `f=0.5` means average of two.
pub fn (a Color) lerp(b Color, f f64) Color {
    return Color{
        a.r * (1.0 - f) + b.r * f,
        a.g * (1.0 - f) + b.g * f,
        a.b * (1.0 - f) + b.b * f,
    }
}

// interpolates between two `Color4`s by `f` factor
// NOTE: `f=0` means fully first `Color4`, `f=1` means fully second, `f=0.5` means average of two.
pub fn (a Color4) lerp(b Color4, f f64) Color4 {
    return Color4{
        a.r * (1.0 - f) + b.r * f,
        a.g * (1.0 - f) + b.g * f,
        a.b * (1.0 - f) + b.b * f,
        a.a * (1.0 - f) + b.a * f,
    }
}

// averages two `Color`s
pub fn (a Color) average(b Color) Color {
    return Color{
        (a.r + b.r) / 2,
        (a.g + b.g) / 2,
        (a.b + b.b) / 2,
    }
}
// averages two `Color4`s
pub fn (a Color4) average(b Color4) Color4 {
    return Color4{
        (a.r + b.r) / 2,
        (a.g + b.g) / 2,
        (a.b + b.b) / 2,
        (a.a + b.a) / 2,
    }
}



/**************************************
 * testing functions
 *************************************/

// returns `true` if `Color` is black (or close to black)
pub fn (c Color) is_black() bool {
    return c.r <= 10e-5 && c.g <= 10e-5 && c.b <= 10e-5
}
// returns `true` if `Color4` is black (or close to black, ignoring alpha)
pub fn (c Color4) is_black() bool {
    return c.r <= 10e-5 && c.g <= 10e-5 && c.b <= 10e-5
}

// returns `true` if `Color4` is fully transparent (or close to fully transparent)
pub fn (c Color4) is_transparent() bool {
    return c.a <= 10e-5
}
// returns `true` if `Color4` is fully opaque (or close to fully opaque)
pub fn (c Color4) is_opaque() bool {
    return c.a >= 1.0 - 10e-5
}





