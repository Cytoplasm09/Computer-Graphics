# Project 01: Raster

This readme will serve as your submission for this [Project 01](https://gfx.cse.taylor.edu/courses/cos350/projects/P01_Raster/v.md.html?scale).

Include all your generated images here and add some context.
Your descriptions may be very short.

Be sure to clearly indicate which images count toward the Elective, Creative Artifact, and/or Extra Credit.
For each Elective / Extra Credit, provide some description of what you implemented, how you implemented it, how you know your implementation is correct, and so on.
Demonstrate your Elective / Extra Credit with a good demo that showcases your feature clearly.

See [GitLab Flavored Markdown (GLFM)](https://docs.gitlab.com/user/markdown/) to see how to include math, images, code, etc. in your submission.


## Raster Line Segment

### Rectangle
![](output/00_rectangle.png)

### Star
![](output/01_star.png)

### Fixed Polygon
![](output/02_fixed_polygon.png)


## Raster Regular Polygon
![](output/03_regular_polygon.png)

Works by dividing the number of sides by $2\pi$ to get the angle increment between each point. Then loop until the angle is greater than $2\pi$, calculating points using sin and cos and adding the angle increment to each point and then rastering the line segment.

It was pretty simple to implement, except for the fact that cos and sin use radians. I was not aware so I wrote it at first using degrees and kept getting angles that were slightly off, probably due to rounding. Once I switched to radians it worked perfectly.

## Raster Circle
### Circle with LERP
![](output/04_circle.png)

### Multiple Circles
![](output/04_circles.png)

Pretty much copied the algorithm that was given to us in the slides. Works by calculating an error each time you write a point and then using that error to see if you need to keep going to the right (+x) or go up one (+y). Each point that is written all 8 quadrants at the same time.

## Generate Fractal Tree
![](output/05_fractal_tree.png)

Pretty much followed the directions that were in the generate_fractal_tree.v file. You have a starting off function that sets up the first branch and from then on you recurse until you reach the max count. For each branch, you branch to the right and to the left, changing the spread and length for each branch and increasing the count by 1.

## Elective - Raster Line Segments from a file
### Original Photo:
![](input/image1.png)

### Rasterized (might need to zoom in as the lines are thin):
![](output/06_raster_from_file.png)

To raster line segments from a file, I used the Loader struct that is provided in the gfx module to open  the text file and read data from it. I used the `get_int_ascii()` function to get each number and the `eat_whitespace()` function to move the stream cursor to the next number. To simpify my code, I put both of those in another function called `read_int()` that would first eat the whitespace and then get the next number.

In the main function, I just read the `width` and `height`, created a new image and then went into a for loop that looped `num_segments` times. Each iteration, it would get point 0 and point 1 from the file and then rasterize the line segment. 

## Creative Artifact - Davis
![](output/08_creative_artifact.png)

For my creative artifact, I thought I would draw a cute lil robot. His name is Davis.

I drew him out of circles, line segments and filled in triangles.

For the yellow background, I just set each pixel in the image to yellow.

The eyes are a bunch of circles. I had a for loop for the white and the pupil that increased the radius with each loop.

The nose is simply a triangle.

The mouth is made from two right triangles as the background and line segments that cut up the two triangles to make the grills. I decided to be fancy and did not hardcode the mouth location and the number of vertical line segments. So if you want you can change the location of the mouth without misaligning anything and caning the number of teeth Davis has simply by changing a variable.


## Extra Credit - Arbitrary Filled Triangle
![](output/07_raster_filled_triangles.png)

For rastering the triangle I always assumed that point A was the left most point, point B was the highest most point, and point C was the right most point. Then before I start rasterizing, I check if those are true by comparing the x and y values of the points and if any of that is not true, then call the function again, but swap certain points. This keeps happening recursively until all the points are in the right place, and then it rasterizes the triangles and then returns.

The way that my algorithm works is that it first finds all the points that the sides fall on. I basically copied and modified the `raster_line_segment` code to find the points that each side falls on and add them to an array. Then through each point on the side `AB` I start at that point and keep going right until I reach the point that is on the same y level on the side `BC`. This is the main algorithm, but there is some edges for the different types of triangles. This works if it is a right angle. 

For an acute angle, the side `AC` needs to be referenced as the ending x value, since there is rows that go from `AB` to `BC`. For those cases I just check the y level of each point on `AB` to see if it is bellow or above point C. If it is above, use `BC`. If it is bellow use `AC`. 

The other case is if the angle is obtuse. For that, I just check if point C is bellow A. If it is, it means the angle is obtuse and I add all the points of `AC` to the `AB` array so that those points are alos looped through, and you get the bottom part of the triangle.

## Extra Credit - LERP w/ Line Segments and Triangles

The linear interpolation for line segments is seen in the raster_star image and the linear interpolation for the triangles is seen in the triangles folder. 

The equation I used to calculate the color at each x or y was `c0.lerp(c1, f64((x - x0)) / f64(dx))` for line segments and `c0.lerp(c1, f64((x - point.x)) / f64((end_x - point.x)))` for triangles. I basically had to divide the current x by the final x. However, because the start x is not always zero, I had to subtract the starting x so that the ratio was accurate.

For the line_segment LERP, I did not want to add another Color parameter to the function and then change all the calls of the function, so instead I made the Color parameter a variable number of arguments using the ...Color syntax. That way you could pass in any number of colors. Then in the main `raster_line_segment()` I just had an if statement to handle the different amount of colors. If only 1 color was specified, I set `c0` and `c1` to equal color. If 2 colors were passed, one would be `c0` and the other `c1`. If no colors were passed, I set both `c0` and `c1` to white. If more than 2 colors are passed, only the first two are used, the others are ignored.


## Reflections

Rasterizing a line segment in all directions gave me some trouble. It was hard trying to think of all the 8 different possible angles and what I had to change for each of them while at the same time keeping the code concise and organized. It took me a while to think of all scenarios and figure out what I had to make negative or what I could just flip the order of the points.

With the triangle it was a little simpler since there was only 3 cases and I had already struggled with the line_segment, so I had a better understanding of the integer arithmetic and could use the line_segment code to help with that.

All the other rasterizations were pretty simple and I could follow the algorithm pretty well. The only thing that I didn't understand was how the integer arithmetic was done using Bresenham's algorithm, so it took me a while to wrap my head around it. My code is still a little messy for the line_segment and probably could be simplified and shortened.

Another thing that I had issues was with the Loader from the gfx module when coding the rasterization from a file. It would throw a runtime error right before I got to the end of the file and wouldn't draw that last segment. After digging through the gfx module for a bit, I found out what the issue was. The `peek()` function that is used in almost all the other function in the Loader file, including the `eat_whitespace()` and `get_int_ascii()` functions, was trying to index out of range. It looks at the current offset and returns it, but if you are at the end of the stream, it still moves the offset and tries to index out of range, which was throwing the error. Therefore, I had to add in an if statement that caught that and just returned 0 instead of trying to index out of range.

