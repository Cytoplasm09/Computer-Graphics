# Project 00: Image

This readme will serve as your submission for this [Project 00](https://gfx.cse.taylor.edu/courses/cos350/projects/P00_Image.md.html?scale).

Include all your generated images here and add some context.
Your descriptions may be very short.

Be sure to clearly indicate which images count toward the Elective, Creative Artifact, and/or Extra Credit.
For each Elective / Extra Credit, provide some description of what you implemented, how you implemented it, how you know your implementation is correct, and so on.
Demonstrate your Elective / Extra Credit with a good demo that showcases your feature clearly.

See [GitLab Flavored Markdown (GLFM)](https://docs.gitlab.com/user/markdown/) to see how to include math, images, code, etc. in your submission.


## Render Gradient
### 8 Steps
![](output/00_gradient_008.png)
### 16 Steps
![](output/00_gradient_016.png)
### 256 Steps
![](output/00_gradient_256.png)

## Over Color Compositing (with alpha)
### A over B
![](output/01_A_over_B.png)
### B over A
![](output/01_B_over_A.png)

## Blend Color Compositing
### A blended over B at 0%
![](output/02_A_blend000_B.png)
### A blended over B at 25%
![](output/02_A_blend025_B.png)
### A blended over B at 50%
![](output/02_A_blend050_B.png)
### A blended over B at 75%
![](output/02_A_blend075_B.png)
### A blended over B at 100%
![](output/02_A_blend100_B.png)


## Color Difference Compositing
### B differenced with C
![](output/03_B_diff_C.png)
### C differenced with B
![](output/03_C_diff_B.png)

## Render Algorithm 0
![](output/04_algorithm0.png)

## Render Algorithm 1
![](output/05_algorithm1.png)

## Elective - Green Screen Composition
Works by passing in a color (the key) and going through each pixel and each color channel and seeing if it is equal to the key +/- the tolerance. If it is within that range, return the same color but with an alpha of 0. That way the original color data is still intact.
### Green keyed out (tolerance=0.1)
![](output/06_green_screen_imgA_green.png)
### Red keyed out (tolerance=0.1)
![](output/06_green_screen_imgA_red.png)

### algorithm 1, blue keyed out (tolerance=0.1)
![](output/06_green_screen_algorithm0_0.1.png)
### algorithm 1, blue keyed out (tolerance=0.2)
![](output/06_green_screen_algorithm0_0.2.png)
### algorithm 1, blue keyed out (tolerance=0.3)
![](output/06_green_screen_algorithm0_0.3.png)


## Creative Arfifact
![](output/07_creative_artifact.png)

This creative artifact is made firstly by blending the kitty.png image with a rendered gradient between blue and purple with a step of 265. Then I loaded in the frame and removed the white background using ```render_green_screen()```. Finally, I composited both of those together to create a nice framed picture with a cat.

If I had more time, I would have written a resizing function so that the frame fills the cat image. 

## Extra Credit - Compositing Color over with alpha of c_bottom <1
Shown in the Over Color Composing Section.
Implemented this by simply running the linear interpolating equation on the alpha channel.

## Extra Credit - Compositing different sized images
I did this by passing a top image starting offset ```point2i``` into the ```render_composite()``` function. That way you can move around the top image and locate it where ever you want.
Then, when saving the output image, an if statements checks to see if x, y is in range of the offset or outside the top image, meaning the image should not go there, so a black transparent color is passed into the composition function.
If x and y are past the offset, then take data from the top image, but subtract the offset from x and y so that it grabs pixels from the start of the top image.

The creative artifact showcases this feature working with different sized images.

### A over B with offset = {-200, -200}
![](output/08_extra_credit_negative_offset.png)
### A over B with offset = {100, 200}
![](output/08_extra_credit_positive_offset.png)

## Reflections

