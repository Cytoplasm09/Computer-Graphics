# Assignment 01: Linear Algebra

This readme will serve as your submission for this [Assignment 01](https://gfx.cse.taylor.edu/courses/cos350/assignments/A01_LinearAlgebra.md.html?scale).

All of the problems should be solved by hand.
Do not use Wolfram|Alpha, MATLAB, Mathematica, or other similar tools.
Show your work.
While not strictly required, depending on the mistake, I can possibly give you partial credit if an answer is incorrect.
Without knowing how you arrived at an answer, a wrong answer without work shown will receive a 0.

Make sure that your final answer is clear, especially when you are showing your work!
A simple way is to place the final answer in an [alert](https://docs.gitlab.com/user/markdown/#alerts).
For example:

>>> [!note] Answer
Here is an equation for a line.

$$ y = mx + b $$
>>>

See [GitLab Flavored Markdown (GLFM)](https://docs.gitlab.com/user/markdown/) to see how to include math, images, code, etc. in your submission.




## Problem 1: Matrix Math

Solve the following simple matrix problems, where

$$\begin{array}{llll}
    A = \left[\begin{array}{cc} 1 & 0 \\ 0 & 1 \end{array}\right], &
    B = \left[\begin{array}{cc} 0 & 1 \\ 1 & 0 \end{array}\right], &
    C = \left[\begin{array}{cc} 1 & 2 \\ 3 & 4 \end{array}\right], &
    D = \left[\begin{array}{cc} -2 & 1 \\ 1.5 & -0.5 \end{array}\right], \\
    \vector{x} = \left[\begin{array}{c} 1.6 \\ -3.1 \end{array}\right], &
    \vector{y} = \left[\begin{array}{c} -3.2 \\ 6.2 \end{array}\right], &
    \vector{z} = \left[\begin{array}{c} 0 \\ 1 \end{array}\right] &
\end{array}$$

1. (3pts) $A (BB) (CD)$. (hint: solve parentheses first)

2. (3pts) $AB + BA$.

3. (3pts) $AC + BC$.

4. (3pts) $ABCDBA\vector{x}$.

5. (3pts) $0.5 * ABCDBA\vector{y}$.

6. (3pts) $-ABCDBA\vector{z}$.



## Problem 2: 2D Objects

Solve the following geometry problems, where

$$\begin{array}{llll}
    \point{p} = (1,2), &
    \point{q} = (6,7), &
    \point{r} = (-2, 6), &
    \vector{v} = (4,4) \\
\end{array}$$

You can assume that all of these objects are defined with respect to the world coordinate system.

1. (3pts) What are the coordinates and type of adding the vector $\vector{v}$ to the point $\point{p}$ (i.e., $\vector{v} + \point{p}$)?

2. (3pts) What are the coordinates and type of the difference $\point{p} - \point{q}$?

3. (3pts) What is the direction that points from $\point{p}$ to $\point{r}$?



## Problem 3: Frames

Suppose that the point $\point{p}$ is defined with respect to the world coordinate system, and the point $\point{q}'$ and vector $\vector{v}'$ are defined wrt the $\frame{f}$ coordinate system (which is defined wrt the world), where

$$\begin{array}{lll}
    \point{p} = (1,2), &
    \point{q}' = (2,4), &
    \vector{v}' = (1, 0) \\
\end{array}$$
$$
    \frame{f} = \left\{\,\begin{array}{l}
        \point{f}_o     = (1,0) \\
        \direction{f}_x = (\sqrt{2}/2, \sqrt{2}/2) \\
        \direction{f}_y = (-\sqrt{2}/2, \sqrt{2}/2)
    \end{array}\right.
$$

1. (3pts) What is the vector defined wrt the world coordinate system that points from $\point{p}$ to $\point{q}'$?

2. (3pts) What is the point defined wrt $\frame{f}$ from adding $\vector{v}'$ to $\point{p}$?

3. (3pts) What is the point defined wrt the world from adding $\vector{v}'$ to $\point{p}$?




### Problem 4: Surface Parameters

For the following problems, suppose that each surface is defined wrt to the local frame $\frame{f}$ below, centered at the origin of the local frame, and aligned to the local major axes.

$$
    \frame{f} = \left\{\,\begin{array}{l}
        \point{f}_o     = (1,1,1) \\
        \direction{f}_x = (0,1,0) \\
        \direction{f}_y = (-1,0,0) \\
        \direction{f}_z = (0,0,1)
    \end{array}\right.
$$


1. (3pts) Find the point on a plane parameterized by $(u,v) = (1,0.5)$.  The point must be wrt the world frame.

2. (3pts) Find the point on a unit sphere (radius $r=1$) parameterized by $(\theta,\phi)=(\pi/2,0)$  The point must be wrt the world frame.

3. (3pts) Find the point on a triangle parameterized by $(\alpha,\beta) = (0.2, 0.4)$, where the three triangle points (defined wrt to the local frame) are $\point{a} = (1,0,0)$, $\point{b} = (0,1,0)$, $\point{c} = (0,0,0)$.  The point must be wrt the world frame.






# Additional Info

Please indicate what help you received outside what was provided in the course.
Include any web resources, books, peers, or AI.


