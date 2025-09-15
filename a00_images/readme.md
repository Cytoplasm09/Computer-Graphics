# Assignment 00: Images

This readme will serve as your submission for this [Assignment 00](https://gfx.cse.taylor.edu/courses/cos350/assignments/A00_Images.md.html?scale).

Please show your work.
While not strictly required, depending on the mistake, I can possibly give you partial credit if an answer is incorrect.
Without knowing how you arrived at an answer, a wrong answer without work shown will receive a 0.

Make sure that your final answer is clear, especially when you are showing your work!
A simple way is to place the final answer in an [alert](https://docs.gitlab.com/user/markdown/#alerts).
For example:

>>> [!note] Answer
Here is an equation for a line.

$$ y = mx + b $$
>>>

Assignments are designed to be doable by hand, but you are encouraged to write code to solve these.
Writing code will give you practice at implementing the solution while also deepening your understanding of the material.

See [GitLab Flavored Markdown (GLFM)](https://docs.gitlab.com/user/markdown/) to see how to include math, images, code, etc. in your submission.




## Problem 1: Image Storage

1. (3pts) What is the maximum number of images could your program handle at one time for each format above?

$4096^2=16,777,216~pixels$

$786 MB = 1024^2~bytes * 768 = 805,306,368~bytes$

$number~of~images = 805,306,368~bytes / (16,777,216~pixels * \_\_bpp / 8~bits~per~byte)$

>>> [!note] Answer
Single precision, floating point HDR images: 4 images

High-precision color images: 8 images

Standard color images: 16 images

Standard color images: encoded after gamma correction of 2.2: 16 images
>>>

2. (3pts) Most of todays digital cameras have sensors whose dynamic range is about 12bits for each color channel. Which of the previous formats will store your image without loss of information?

For a format to store all 3 color channels with all 12bits of data, you would need at the minimum a bpp of $3~color~channels*12~bits$ which is 36 bpp.

>>> [!note] Answer
The only formats that will store the image without loss are the <mark>single precision, floating point HDR image</mark> and <mark>high-precision color image</mark>.
>>>

3. (3pts) For efficiency reasons, you are unable to store all the photographs at their highest quality.  You can save memory in one of the two ways: drop color precision or drop image resolution.  For each of these simplifications, describe what kind of artifacts you will introduce.  In the case of the color depth, describe the changes to image quality when changing between 96bpp, 48bpp, 24bpp-gamma, 24bpp-linear.

>>> [!note] Answer
If you were to drop the resolution, you would start to notice pixelation, and you would lose a lot of detail. Depending on the sampling type, you might also notice colors popping due to the conversion picking a bad sampling point.

If you were to drop the color precision, you would start to notice color banding or posterization, since there isn't enough of a variety of colors to represent the image. Caning from 96bpp to 48bpp would not cause any noticeable difference since you still have enough bits to store 12 bits for each color channel. If the image contained HDR data you might see some clipping or flattening some of that brightness since it doesn't fit in the 16bits given for each channel. Changing from 48bpp to 24bpp-gamma you would start to nice some color banding, since you run out of bits to store the color data. You might also notice clipping in the shadows or highlights where there isn't enough dynamic range or bits to represent those colors. Changing from 24bpp-linear to 24bpp-gamma, you would still see the color banding and clipping but the image would also appear to have more contrast, since the highlights would be brighter and the shadows would be darker, due to the gamma correction.
>>> 



## Problem 2: Transfer Function
Operation: $Gamma~Corrected~Value = (\tfrac{value}{255})^{\tfrac{\gamma}{2.2}} * 255$ \
Used transfer_function.py to compute values.


1. (3pts) Image is stored with non-linear gamma-correction using $\gamma = 2.2$.  
    Hint: the $\gamma$ and data type of image matches display.

>>> [!note] Answer
[0, 51, 102, 153, 204, 255]
>>>
2. (3pts) Image is stored with non-linear gamma-correction using $\gamma = 2.0$.

>>> [!note] Answer
[0, 59, 110, 160, 208, 255]
>>>

3. (3pts) Image is stored linearly (no gamma-correction).

>>> [!note] Answer
[0, 122, 168, 202, 230, 255]
>>>




## Problem 3: Image Compositing

1.  (3pts)
    Write the color and coverage results of $A\textbf{ over }B$ for the following cases in pre-multiplied form (same as above, i.e., $(c'_{(A\textbf{ over }B)}, \alpha_{(A\textbf{ over }B)})$).  Note: the given colors are in RGBA format, and they are not pre-multiplied.

    1. $A=(1.0,1.0,1.0,1.0)$, $B=(0.5,0.5,0.5,0.5)$
    2. $A=(0.5,0.5,0.5,0.5)$, $B=(0.5,0.5,0.5,0.5)$
    3. $A=(0.0,0.0,0.0,0.0)$, $B=(0.5,0.5,0.5,0.5)$
    4. $A=(0.0,0.0,0.0,0.0)$, $B=(0.5,0.5,0.5,0.0)$

    Used image_compositing.py to compute values.

    >>> [!note] Answer
    a. (1.0, 1.0, 1.0), $\alpha$=1.0 \
    b. (0.375, 0.375, 0.375), $\alpha$=0.75 \
    c. (0.25, 0.25, 0.25), $\alpha$=0.5 \
    d. (0.0, 0.0, 0.0), $\alpha$=0.0
    >>>


2. (3pts)
    Suppose that for each pixel, the area covered by $A$ does _not_ overlap with the one covered by $B$.  Given this specific set up, answer the following questions.

    1. Write the expression for the resulting pre-multiplied color and coverage.
    2. What are the restrictions of the possible values of $\alpha_A$ and $\alpha_B$?
    3. Is $\textbf{over}$ commutative?  In other words, does $A\textbf{ over }B = B\textbf{ over }A$?

    >>> [!note] Answer
    a. $color=c'_A+c'_B,~ coverage=\alpha_A+\alpha_B$ \
    b. $\alpha_A$ and $\alpha_B$ must both be between 0 and 1, and they can't add up to more than 1. This is because they represent a proportion of how much of each image is on the pixek, and you can't have more than 100% of a pixel. It must be between 0 and 1 so that it represents some percentage of the color. \
    c. Yes, since they do not overlap, it does not matter with one is on top as they won't interfere with each other.
    >>>

3. (3pts)
    Using the expression you derived above, compute the pre-multiplied color and coverage results of $A \textbf{ over } B$ where $A = (1.0, 0.0, 0.0, 0.5)$ and $B = (0.0, 0.0, 1.0, 0.5)$ (colors are not pre-multiplied) and either...

    1. their coverages are statistically independent (i.e., they overlap).
    2. their coverages do _not_ overlap.

    >>> [!note] Answer
    1. (0.5, 0.0, 0.25) $\alpha$=0.75
    2. (0.5, 0.0, 0.5) $\alpha$=1
    >>>



## Problem 4: Physical Vector Graphic

Include two images here.

1. One photo should be from the same point of view as the viewing eye when you were drawing.  The image and the world should line up.  This _could_ make seeing your artwork difficult.

2. One photo should be from a _slightly_ different point of view, so you can see your image well.  Note: you should be able to see the pretty or interesting subject in this photo.


For example:

![](images/image0.png)
![](images/image1.png)



## Problem 5: Digital Vector Graphic

Include your vector graphic file and image here.


```
4032 3024
25
1235 1095  864 1095
864 1095 1070 969
1070 969 1443 969
2183 1082 2029 1012
2029 1012 1673 1170
1673 1170 1673 1301
1673 1301 2337 1301
1673 1170 1494 1107
1494 1107 1327 1170
1327 1170 1327 1283
1327 1283 1673 1283
1449 1170 1449 1283
1574 1170 1574 1283
1673 1170 984 1170
984 1170 1396 1049
1396 1049 1526 823
1526 823 3226 823
3226 823 3331 919
3331 919 2331 919
1553 980 1763 980
1763 980 1765 880
1765 880 1553 980
1913 980 2133 980
2133 980 2132 880
2132 880 1913 980
```

![](images/image2.png)







# Additional Info

Please indicate what help you received outside what was provided in the course.
Include any web resources, books, peers, or AI.

Used ChatGPT to help explain some concepts such as pre-multiplied vs not pre-multiplied and to quickly format/parse data into markdown and math.
