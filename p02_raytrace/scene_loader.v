module main

import os
import json


/*******************************************************
 * scene loading and saving functions.
 * This file probably does not need to be edited.
 ******************************************************/

// constructor that loads a `Scene` from a JSON file
fn Scene.load(path string) !Scene {
    // load and decode scene from JSON file
    data := os.read_file(path)!
    scene := json.decode(Scene, data)!
    return update_struct_after_load(scene)
}

// converts `Scene` to string in JSON format, which can be written to a file
fn (scene Scene) as_json() string {
    return json.encode(scene)
}

// writes `Scene` to JSON file
fn (scene Scene) save(path string) {
    os.write_file(path, scene.as_json()) or { panic("Could not write JSON") }
}



/********************************************************************
 * general functions to update Scene info after loading from file.
 * NOTE: the following functions should not need to be changed.
 *******************************************************************/

// updates scene structs and fields after loading from JSON, uses compile-time reflection and recursion.
// NOTE: any `update_struct_after_load` method defined on struct takes precedence!!!
// NOTE: should not have to touch this method
fn update_struct_after_load[T](o T) T {
    // handle special cases where struct has `update_struct_after_load` defined
    $for m in o.methods {
        $if m.name == "update_struct_after_load" {
            // call custom `update_struct_after_load` for struct
            return o.update_struct_after_load()
        }
    }
    // did not have custom `update_struct_after_load`, so update fields
    return update_fields_after_load(o)
}

// updates scene structs and fields after loading from JSON, uses compile-time reflection and recursion.
// NOTE: should not have to touch this method
fn update_fields_after_load[T](o T) T {
    // handle all the built-in types and everything else.
    // NOTE: arrays are handled specially
    mut result := T{}
    $for field in T.fields {
        $if       field.typ is $int     { result.$(field.name) = o.$(field.name)                          }
        $else $if field.typ is $float   { result.$(field.name) = o.$(field.name)                          }
        $else $if field.typ is $string  { result.$(field.name) = o.$(field.name)                          }
        $else $if field.typ is $enum    { result.$(field.name) = o.$(field.name)                          }
        $else $if field.typ is $array   { result.$(field.name) = update_array_after_load(o.$(field.name)) }
        $else                           { result.$(field.name) = update_struct_after_load(o.$(field.name))       }
    }
    return result
}

// updates generic array fields of scene structs after loading from JSON
// NOTE: must handle these specially
// NOTE: should not have to touch this method
fn update_array_after_load[T](a []T) []T {
    // handle generic arrays with care
    mut result := []T{ cap:a.len }
    for i in a { result << update_struct_after_load(i) }
    return result
}








