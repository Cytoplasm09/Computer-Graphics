module main

import gfx.maths { Frame, Point, Normal, Size2, Size2i, Direction }
import gfx.colors { Color }

/************************************************************************
* structs used to define a scene
*
* NOTE: if any post-load processing needs to happen on structs
*       after loading from JSON file, create additional
*       `update_struct_after_load` methods below!
*
*       ex: a `Frame` can have lookat parameters (`eye`, `target`, `up`)
*           specified instead of usual params (`o`, `x`, `y`, `z`).
************************************************************************/

// `Scene` contains all information about what and how to render
struct Scene {
pub:
    background_light Color = Color.gray()  // background, used when `Ray` misses everything
    ambient_light    Color = Color.gray()  // hack to approximate indirect lighting in `Scene`

    // `Camera` describes from where and how to render the `Scene`
    camera Camera = Camera{}

    // array of `Light`s that directly illuminate the `Surface`s in `Scene`
    lights [] Light = [ Light{} ]

    // array of `Surface`s that make up objects in `Scene`
    surfaces [] Surface = [ Surface{} ]


    /**********************************************************************
     * the following fields make specifying `Color`s in JSON a bit easier
     * by using names of color instead of RGB values.
     * NOTE: these names are converted to `Color`s in the non-public
     *      `Scene.update_struct_after_load` method below.
     *********************************************************************/
    background_light_name string  // `background_light` "color" by name
    ambient_light_name    string  // `ambient_light` "color" by name
}

// `Camera` of `Scene` that describes from where and how to render
struct Camera {
pub:
    // extrinsic parameters of Camera
    // `Frame` of `Camera`, describing position (`o`) and orientation (`x`,`y`,`z`)
    frame  Frame = Frame{
        o: Point.new(0.0, 0.0, 1.0)  // location of center / focal point (`o`)
        x: Direction.x_axis()        // right direction
        y: Direction.y_axis()        // up direction
        z: Direction.z_axis()        // backwards direction ('-z' is forwards)
    }

    // "physical" parameters of Camera sensor ("film")
    size     Size2 = Size2.new(1.0, 1.0)  // "physical" size of sensor (in world space)
    distance f64   = 1.0                  // distance between focal point of `Camera` and center of sensor
    /*********************************************************************************************
     * NOTE: the field of view of `Camera` is determined from `size` and `distance` together
     *********************************************************************************************/

    // intrinsic parameters of Camera sensor ("film")
    resolution Size2i = Size2i.new(512, 512)  // resolution of sensor (in pixels)
    samples    int    = 1                     // number of samples to take for each pixel
    /**************************************************************************************
     * NOTE: `samples` is total number of samples to take for each pixel.  for example,
     * - samples= 1 : sample pixel only once right through middle
     * - samples= 9 : sample pixel  9 times in a 3x3 grid
     * - samples=25 : sample pixel 25 times in a 5x5 grid
     ***************************************************************************************/
}

// `Light` that directly illuminates `Surface`s in `Scene`
struct Light {
pub:
    kl Color = Color.white()        // intensity of direct Light. can have values >1
    frame Frame = Frame{            // position and orientation (`z`) of Light in Scene
        o: Point.new(0.0, 0.0, 5.0)
        x: Direction.x_axis()
        y: Direction.y_axis()
        z: Direction.z_axis()
    }
}

// shape of a `Surface`
enum Shape {
    sphere        // sphere that has a center and radius
    plane         // plane that has a "center" and normal and is unbounded (extends forever)
}

// renderable `Surface` that makes up the `Scene`
struct Surface {
pub:
    shape Shape = .sphere   // determines shape of `Surface` (ex: `sphere`, `plane`)
    size f64 = 1.0          // size of `Surface` (if applicable, ex: radius of sphere)
    frame Frame             // position and orientation (if applicable) of `Surface` in `Scene`
    material Material       // reflection properties of `Surface`
}

// reflective properties of a `Surface`
struct Material {
pub:
    /************************************************************************
     * `Color`s below are really capturing the ratio of `Light` reflected
     ************************************************************************/
    kd Color = Color.white()  // diffuse / ambient ("color" of object)
    ks Color = Color.black()  // specular (how "shiny" is object)
    n  f64   = 10.0           // glossiness (sharpness of specular lobe, small:rough, large:glossy)
    kr Color = Color.black()  // reflection (0:no reflection, 1:perfect mirror)

    /**********************************************************************
     * the following fields make specifying `Color`s in JSON a bit easier
     * by using names of color instead of RGB values.
     * NOTE: these names are converted to `Color`s in the non-public
     *      `Material.update_struct_after_load` method below.
     *********************************************************************/
    kd_name string  // diffuse (`kd`) "color" by name
    ks_name string  // specular (`ks`) "color" by name
    kr_name string  // reflection (`kr`) "color" by name
}





/************************************************************************************
 * special functions to update `Scene` info after loading from file.
 * for example, create additional `update_struct_after_load` methods to do things such as:
 *
 * - load a texture from external PNG file given the filename,
 * - load a mesh from an external STL file given the filename,
 * - build an acceleration structure based on geometry data.
 *
 * NOTE: these `Struct.update_struct_after_load` "override" base functionality in generic
 *       `update_struct_after_load` seen below.
 ************************************************************************************/

// updates `Scene` after loading by converting named colors to `Color`
fn (scene Scene) update_struct_after_load() Scene {
    // update all fields of scene with possible override if named colors are used
    updated_scene := update_fields_after_load(scene)

    return Scene {
        ...updated_scene  // use updated fields

        // override updated fields, but fall back to `Color` if name does not exists
        background_light: Color.from_name_fallback(scene.background_light_name, updated_scene.background_light)
        ambient_light:    Color.from_name_fallback(scene.ambient_light_name,    updated_scene.ambient_light)
    }
}

// updates `Material` after loading `Scene` by converting named colors to `Color`
fn (material Material) update_struct_after_load() Material {
    // update all fields of material with possible override if named colors are used
    updated_material := update_fields_after_load(material)

    return Material {
        ...updated_material  // use updated fields

        // override updated fields, but fall back to `Color` if name does not exists
        kd: Color.from_name_fallback(material.kd_name, updated_material.kd)
        ks: Color.from_name_fallback(material.ks_name, updated_material.ks)
        kr: Color.from_name_fallback(material.kr_name, updated_material.kr)
    }
}

// updates `Camera` aftor loading `Scene` by converting lookat frames to conventional frames
// which will also scale the width and height by the new distance.  This is useful for setting
// distance,width,height to desired FoV, but moving in/out the focus plane (does not matter with
// pinhole cameras)
fn (camera Camera) update_struct_after_load() Camera {
    if !camera.frame.is_lookat() {
        return camera
    }

    return Camera {
        ...camera
        frame: camera.frame.as_frame()
        distance: camera.frame.lookat_distance()
        size: camera.size.scale(camera.frame.lookat_distance() / camera.distance)
    }

}



/*******************************************************
 * convenience getters
 ******************************************************/

// convenience method to return the location of a `Light` (`frame.o`)
fn (light Light) o() Point {
    return light.frame.o
}

// convenience method to return the location of a `Surface` (`frame.o`)
fn (surface Surface) o() Point {
    return surface.frame.o
}

// convenience method to return the normal of a `Surface` (`frame.z`)
fn (surface Surface) normal() Normal {
    return surface.frame.z.as_normal()
}


