module gfx_utils

import os
import strings

/******************************************************************
 * convenience tools for loading data from text file
 * see `image_netpbm.v`
 *****************************************************************/

// simple struct to aid in loading data from text file
pub struct Loader {
pub:
    data []u8
pub mut:
    offset int
}

// constructor to start loading data from file
pub fn Loader.load(filename string) Loader {
    data := os.read_bytes(filename) or { panic(err) }
    return Loader{ data: data }
}

// peek at the next byte (but do not consume)
pub fn (mut loader Loader) peek() u8 {
    return loader.data[loader.offset]
}

// get next byte and advance (consume)
pub fn (mut loader Loader) get() u8 {
    d := loader.peek()
    loader.offset += 1
    return d
}

// `true` if next byte is a digit (`0`,`1`,...,`9`)
pub fn (mut loader Loader) next_is_digit() bool {
    match loader.peek() {
        `0` ... `9` { return true }
        else { return false }
    }
}

// `true` if next byte is alpha (`a`,`b`,...,`z`,`A`,`B`,...`Z`)
pub fn (mut loader Loader) next_is_alpha() bool {
    match loader.peek() {
        `a` ... `z` { return true }
        `A` ... `Z` { return true }
        else { return false }
    }
}

// `true` if next byte is `#`, which can be interpreted as the start of a comment
pub fn (mut loader Loader) next_is_comment() bool {
    return loader.peek() == `#`
}

// `true` if next byte is whitespace character (space ` `, newline `\n`, tab `\t`, carriage return `\r`)
pub fn (mut loader Loader) next_is_whitespace() bool {
    match loader.peek() {
        ` `  { return true }
        `\n` { return true }
        `\t` { return true }
        `\r` { return true }
        else { return false }
    }
}

// `true` if next byte is newline character (`\n`)
pub fn (mut loader Loader) next_is_newline() bool {
    return loader.peek() == `\n`
}

// returns next character as `int` (consumes)
pub fn (mut loader Loader) get_digit_ascii() int {
    return int(loader.get() - `0`)
}

// returns next set of characters as `int` (continues to consume while next character is a digit)
pub fn (mut loader Loader) get_int_ascii() int {
    mut v := 0
    for loader.next_is_digit() {
        v = v * 10 + loader.get_digit_ascii()
    }
    return v
}

// returns next `bytes` characters as `int`, read in binary (consumes `bytes` characters)
pub fn (mut loader Loader) get_int_binary(bytes int) int {
    mut v := 0
    for _ in 0..bytes {
        v = v * 256 + int(loader.get())
    }
    return v
}

// consumes and ignores next set of characters as long as they are whitespace characters (space ` `, newline `\n`, tab `\t`, carriage return `\r`)
pub fn (mut loader Loader) eat_whitespace() {
    for loader.next_is_whitespace() {
        loader.get()
    }
}

// returns next set of characters up until next whitespace (` `,`\n`,`\t`,`\r`) as `string` (consumes all characters of string)
// NOTE: this method will **NOT** consume the stopping whitespace character
pub fn (mut loader Loader) get_word() string {
    mut s := strings.new_builder(10)
    for !loader.next_is_whitespace() {
        s.write_u8(loader.get())
    }
    return s.str()
}

// returns next set of characters up until next newline (`\n`) as `string` (consumes all characters of string)
// NOTE: this method will **NOT** consume the stopping newline character
pub fn (mut loader Loader) get_string() string {
    mut s := strings.new_builder(100)
    for !loader.next_is_newline() {
        s.write_u8(loader.get())
    }
    return s.str()
}
