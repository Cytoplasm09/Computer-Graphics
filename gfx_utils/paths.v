module gfx_utils

import os

const path_base := get_path()

pub fn get_path() string {
    path_, _, _ := os.split_path(os.args[0])
    return path_
}
pub fn get_output(file string) string { return "${path_base}/output/${file}" }
pub fn get_input(file string) string { return "${path_base}/input/${file}" }
pub fn get_output_ref(file string) string { return "${path_base}/output_ref/${file}" }  // punchout


