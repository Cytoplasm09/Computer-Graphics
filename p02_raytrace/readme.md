# Project 02: Raytrace

This readme will serve as your submission for this [Project 02](https://gfx.cse.taylor.edu/courses/cos350/projects/P02_Raytrace/v.md.html?scale).

Include all your generated images here and add some context.
Your descriptions may be very short.

Be sure to clearly indicate which images count toward the Elective, Creative Artifact, and/or Extra Credit.
For each Elective / Extra Credit, provide some description of what you implemented, how you implemented it, how you know your implementation is correct, and so on.
Demonstrate your Elective / Extra Credit with a good demo that showcases your feature clearly.

See [GitLab Flavored Markdown (GLFM)](https://docs.gitlab.com/user/markdown/) to see how to include math, images, code, etc. in your submission.


## Generated Images

### Simple Sphere
![](output/00_sphere.png)

### Sphere with Ambient light
![](output/01_sphere_ambient.png)

Ambient light is hacked by assuming that the object gives off the same amount of "ambient" light no matter where you look at it from.

### Room made out of spheres
![](output/02_sphere_room.png)

### Simple Plane
![](output/03_plane.png)

### Room made out of planes
![](output/04_plane_room.png)

### Ball sitting on a plane
![](output/05_ball_on_plane.png)

### Balls on plane
![](output/06_balls_on_plane.png)

Two colored balls on plane with two light sources. The cyan ball has a lot of specularity, which can be seen in the image through the separation of light sources reflected from it. The red ball is bigger but has less specularity, so the light reflection is more diffused and softer, making the two light sources blend into one.

### Balls on plane (with reflective plane)
![](output/07_reflections.png)

Reflections work by shooting a reflection ray that is just a reflection of the camera/viewer ray across the intersection normal. That ray is then put into the `irradiance()` function and it is recursed up to 5 times.

### Balls on plane (with antialiasing)
![](output/08_antialiased.png)

The camera has a sample of 9, meaning that it shoots 9 rays through each pixel and averages the color, in order to remove sharp edges.

### Refractions Elective - Balls on plane with a glass sphere in front (refractions)
![](output/09_refractions.png)

To make refractions, work I added a `n_index` variable to the `Material` struct to store the index of refraction and a `kt` variable to store the amount of light that goes through the object and refracts. This also represents opacity. The algorithm is pretty similar to reflections: if `kt` is non-zero compute all the variables needed for the refraction/transition ray and then recursively raytrace and scale it by the refraction amount/opacity. A difference is that I scale the already accumulated color by the opacity (without the reflected color) before adding this to show opacity. The only other difference is that I use the Fresnel equations to calculate the reflection to refraction ratio. Before adding the color to the `accum` color I scale both the refracted and reflected colors by the ratios that are calculated. The other thing I had to add was the `to and from` refraction index. I mostly assumed that the `from_index` is air, as I call the irradiance function in `raytrace.v` with a value of 1, which is the index for air, and then use the intersection material's index for the `to_index.` 

This doesn't take care of the case of when light leaves a glass sphere, as the material's index is the both the `from_n` and the `to_n`. I didn't have an easy way to check if I was inside the shape in order to take care of that and set the `to_n` to air.

The glass sphere looks pretty good, but it doesn't look totally right or natural. I don't know if this is because Snell's law isn't the most accurate or if there is a miscalculation in my transition rays. I also am not 100% confident on my Fresnel equations. They seem to work but I don't have a good way to be totally sure the image looks like It's supposed to. There is no reference images to compare to :(

### Multi-threading Elective - Two reflective planes with a glass sphere in between
![](output/10_multithreaded.png)

This scene is supposed to maximize reflections and refractions to show off the speed of multithreading (but it also looks cool).
It also uses antialiasing with a sample of 9.

The way I implemented multithreading is that I put the raytracing code in another function and then "spawned" a thread for each function call, so that the function could run simulation on different threads. I called the function for each thread that was available (however, I used only 90% of the available "cpus"). In the `thread_renderer()` function, I wrote all the pixels to a different image and then after it was done raytracing, I locked the `finalImage` and copied over the pixels. In the main function I put all the threads in an array, so that I could call `.wait()` on the array and have it wait till all threads are done before returning the final image.

I tried out a few different way of dividing up pixels. My first approach was to simply use modulus division and only raytrace a pixel if the `x+y` coordinates modulus divided by the total number of threads equaled the current thread number. If it wasn't, it meant that it wasn't its pixel, and it would just `continue` in the for loop. This sort of interlaced the pixels, and it worked pretty well. However, it meant that I still had to loop through the whole resolution of the final picture, and would skip every other pixel, which is not the most efficient, and each thread was accessing random parts of the image, which might not be the most efficient as its accessing random parts of the array, and it creates more room for error if something goes wrong.

My next implementation was a simple width split. I divided up the width of the image by the number of cpus available and gave each thread a different range of `x` values to iterate through. This created strips that each thread rendered. This method was a bit messier to code since I had to calculate the start and end coordinates for each thread.

The last implementation, was an adaptation on that last one, where instead of strips, you have chunks that each thread renders. I had to calculate the start and end points instead of just an `x` coordinate. This was definitely the messiest to code, because I had to split up a 1 dimensional thread number into two x and y chunk sizes. To do this I used a helper function called `find_closest_factors()` that basically found the pair of factors of some number with the least difference between each other. That way I could create even rectangles and split up the image into reasonable chunks. Then, instead of iterating through each thread, I iterated through each chunk and spawned a thread for each one. This way felt the most proper and I spend the most time implementing it so that's what I went with.

Overall they all preformed pretty similarly, with interlaced being the fastest on average by a little bit. 

Average run times for each implementation: \
Chunks: 18.33sec \
Strips: 17.57sec \
Interlaced: 17.03sec \

### Creative Artifact
![](output/11_creative_artifact.png)

I got the idea for this when making the scene for multithreading. I messed up my coordinate frames, and it looked something like that, and I thought it looked really cool, almost felt like a cinematic still. I had one glass sphere but the planes were rotated the wrong way, so the sphere was cutting into one of the planes, and it almost looked like a water reflection, with the sphere being partway into the water.

I thought it would look even cooler with a solid sphere inside the glass sphere, giving the spheres a sort of core. I then added a few more sphere with different colored cores and places them around the scene, some floating and some cut into the bottom plane. I colored the planes blue and cyan to create a nice gradient. 

For the lights, I had one front on white light to give the colored cores more saturation. I had another blue light above the main sphere to kind of color the glass blue, and then I had another light pretty far away behind the main sphere that was green and gave a sort of accent on the bottom plane.