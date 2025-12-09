# Pathtracing Renderer

For my final I decided to implement the renderer from the textbook "RayTracing in One Weekend."

I have already implemented everything from the first book, and am now working through the second book.
So far I have implemented motion and the bounding volume hierarchy, with plans to implement texture mapping, lights, and quadrilaterals.
I haven't looked much at the last book yet, but will probably implement a few things from there too.

Apart from the book, I have also implemented multi-threading and an image class for convince. 
The image class is used to save images to actual files and store them in memory, rather than just printing out the colors to std::cout.
I have also implemented a scene class, that contains the world (list of hittable/aabb) and the camera object.
I then moved over all the rendering and multi-threading code to the scene class, so the camera class isn't so congested and doesn't have to deal with images.
I also added in a nice progress log that prints a progress bar for each thread and a total progress percentage, since the method provided in the book doesn't work with multiple threads.
In the future, I plan to create a parses function that can read in a scene file (probably JSON) and import it and render it.

## Update

I have finished going through the second book, and have implemented everything in there except for volumes and perlin noise. I started working through the second book but only got to the first Montes Carlos implementation (stratified sampling).
I don't think I will be implementing anymore from that book though, since it started getting into complex math that I did not understand.

I also now have a render class that simply renders a scene and manages the console output logging.
I started working on a parser to convert the JSON scene files we used for project 2 into a scene object, but am not finished yet.

## Final Update

I have written two JSON parsers: one that renders JSON files from project 2 and one that renders JSON files based on this raytracer (structure wise).


# Why I chose this project
I thought that the first raytracer was fascinating, especially seeing and implementing all the parts that come together to the produce the final image. By the end of the that project, I had wanted to continue developing, adding in more calculations and repalaing current ones with better algorithms.

Thus, I really wanted to do the path tracer, as it is another method to rendering and looks even more realistic than the raytracer.

My intentions with this project are to continue developing it after the course finishes. I definitely want to implement everything in the books, and I am currently thinking about rewriting it in another language, though I don't know which language would best suit it. I really have enjoyed the structured yet simple nature of Java, but I don't know how the performance would compare to C/V or C++. 

Rewriting would also help me to better understand the code itself, as there are some parts that are a little fuzzy right, that I have a general idea of how it works, but I don't know specially why it works and haven't spent a lot of time trying to figure that out as I have been just trying to get through the material in the book.

But I also didn't want to write it in a different language to begin with, because I didn't know what the final path tracer would look like, and therefore it would be much harder to structure my code without having the final picture. But now that I have at least the basic process, it is much easier to translate that and restructure it in another language.

However, I don't think I have the time to do that for the final. My goals is to implement as much as possible from the books and understand how everything fits together, to just get a better understanding of what each part of the renderer does. It would also be cool to just be able to create the images that are in the book and know the code that computes those.

# Showcase


## Images from the book

![](pngs/bouncing_spheres.png)

![](pngs/checkered_spheres.png)

![](pngs/earth.png)

![](pngs/quads.png)

![](pngs/simple_light.png)

![](pngs/cornell_box.png)

![](pngs/final_scene.png)

## Images from project 2 (with a JSON parser)

![](pngs/08_antialiased.json.png)

![](pngs/08_antialiased.json.png)

![](pngs/09_refractions.json.png)

![](pngs/10_multithreaded.json.png)

![](pngs/11_creative_artifact.json.png)

## AI Generated Scenes

![](pngs/floating_pyramids.png)

![](pngs/glass_gallery.png)

![](pngs/metallic_forest.png)

![](pngs/neon_room.png)

![](pngs/ring_world.png)