# Linear Algebra for Graphics: Worked Problems

Worked problems in the linear algebra behind rendering: matrix arithmetic, the difference between points, vectors and directions, transforming between coordinate frames, and evaluating parametric surfaces (planes, spheres and triangles) in world space. All problems were solved by hand.


## Problem 1: Matrix Math

Solve the following simple matrix problems, where

$$\begin{array}{lllll}
    A = \left[\begin{array}{cc} 1 & 0 \\ 0 & 1 \end{array}\right], &
    B = \left[\begin{array}{cc} 0 & 1 \\ 1 & 0 \end{array}\right], &
    C = \left[\begin{array}{cc} 1 & 2 \\ 3 & 4 \end{array}\right], &
    D = \left[\begin{array}{cc} -2 & 1 \\ 1.5 & -0.5 \end{array}\right], \\
    \bf{x} = \left[\begin{array}{c} 1.6 \\ -3.1 \end{array}\right], &
    \bf{y} = \left[\begin{array}{c} -3.2 \\ 6.2 \end{array}\right], &
    \bf{z} = \left[\begin{array}{c} 0 \\ 1 \end{array}\right] &
\end{array}$$

1. $A (BB) (CD)$. (hint: solve parentheses first)

$$ 
BB = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
CD = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right] \\
A(BB) = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
$$
> [!NOTE]
> **Answer**
>
> $A(BB)(CD) = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]$

2. $AB + BA$.

$$
AB = \left[\begin{matrix} 0 & 1 \\ 1 & 0\end{matrix}\right]
BA = \left[\begin{matrix} 0 & 1 \\ 1 & 0\end{matrix}\right]
$$
> [!NOTE]
> **Answer**
>
> $AB + BA = \left[\begin{matrix} 0 & 2 \\ 2 & 0\end{matrix}\right]$

3. $AC + BC$.

$$
AC = \left[\begin{matrix} 1 & 2 \\ 3 & 4\end{matrix}\right]
BC = \left[\begin{matrix} 3 & 4 \\ 1 & 2\end{matrix}\right]
$$
> [!NOTE]
> **Answer**
>
> $AB + BA = \left[\begin{matrix} 4 & 6 \\ 4 & 6\end{matrix}\right]$

4. $ABCDBA\bf{x}$.

$$
BC = \left[\begin{matrix} 3 & 4 \\ 1 & 2\end{matrix}\right]
DB = \left[\begin{matrix} 1 & -2 \\ -0.5 & 1.5\end{matrix}\right]
AA(BC)(DB) = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
AA(BCDB)\bf{x} = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
$$
> [!NOTE]
> **Answer**
>
> $ABCDBA\bf{x} = \left[\begin{matrix} 1.6 \\ -3.1\end{matrix}\right]$

5. $0.5 * ABCDBA\bf{y}$.

   $$
   ABCDBA = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
   (ABCDBA)(\bf{y}) = \left[\begin{matrix} -3.2 \\ 6.2 \end{matrix}\right]
   $$
> [!NOTE]
> **Answer**
>
> $0.5 * ABCDBA\bf{y} = \left[\begin{matrix} 1.6 \\ -3.1\end{matrix}\right]$

6. $-ABCDBA\bf{z}$.

   $$
   ABCDBA = \left[\begin{matrix} 1 & 0 \\ 0 & 1\end{matrix}\right]
   (ABCDBA)(\bf{z}) = \left[\begin{matrix} 0 \\ 1 \end{matrix}\right]
   $$
> [!NOTE]
> **Answer**
>
> $-ABCDBA\bf{z} = \left[\begin{matrix} 0 \\ -1 \end{matrix}\right]$


## Problem 2: 2D Objects

Solve the following geometry problems, where

$$\begin{array}{llll}
    \tilde{\bf{p}} = (1,2), &
    \tilde{\bf{q}} = (6,7), &
    \tilde{\bf{r}} = (-2, 6), &
    \bf{v} = (4,4) \\
\end{array}$$

You can assume that all of these objects are defined with respect to the world coordinate system.

1. What are the coordinates and type of adding the vector $\bf{v}$ to the point $\tilde{\bf{p}}$ (i.e., $\bf{v} + \tilde{\bf{p}}$)?

$(4,4) * (1,2) = (5, 6)$
> [!NOTE]
> **Answer**
>
> $\bf{v} + \tilde{\bf{p}} = point~(5, 6)$

2. What are the coordinates and type of the difference $\tilde{\bf{p}} - \tilde{\bf{q}}$?

$(1, 2) - (6, 7) = (-5, -5)$
> [!NOTE]
> **Answer**
>
> $\tilde{\bf{p}} - \tilde{\bf{q}} = vector~(-5, -5)$

3. What is the direction that points from $\tilde{\bf{p}}$ to $\tilde{\bf{r}}$?

$(-2, 6) - (1, 2) = vector~(-3, 4)$ \
normalize: $\tfrac{\bf{v}}{\bf{||v||}}=\tfrac{(-3, 4)}{5}$
> [!NOTE]
> **Answer**
>
> $\tilde{\bf{p}}$ to $\tilde{\bf{r}} = direction~(\tfrac{-3}{5}, \tfrac{4}{5})$


## Problem 3: Frames

Suppose that the point $\tilde{\bf{p}}$ is defined with respect to the world coordinate system, and the point $\tilde{\bf{q}}'$ and vector $\bf{v}'$ are defined wrt the $\v{\bf{f}}$ coordinate system (which is defined wrt the world), where

$$
\begin{array}{lll}
    \tilde{\bf{p}} = (1,2), &
    \tilde{\bf{q}}' = (2,4), &
    \bf{v}' = (1, 0) \\
\end{array}
$$
$$
    \v{\bf{f}} = \left\{\,\begin{array}{l}
        \tilde{\bf{f}}_o     = (1,0) \\
        \^{\bf{f}}_x = (\sqrt{2}/2, \sqrt{2}/2) \\
        \^{\bf{f}}_y = (-\sqrt{2}/2, \sqrt{2}/2)
    \end{array}\right.
$$

1. What is the vector defined wrt the world coordinate system that points from $\tilde{\bf{p}}$ to $\tilde{\bf{q}}'$?

FORMULA to transform wrt world: $\tilde\p = \tilde\f'_o + p'_x \hat\f'_x + p'_y \hat\f'_y$ \
$\tilde{\bf{q}}= (1, 0) + (2)(\sqrt{2}/2, \sqrt{2}/2) + (4)(-\sqrt{2}/2, \sqrt{2}/2) = (1, 0) + (\sqrt{2}, \sqrt{2}) + (-2\sqrt{2}, 2\sqrt{2}) = (1-\sqrt{2}, 3\sqrt{2}) = (-0.141, 4.24)$ \
$\tilde{\bf{q}} - \tilde{\bf{p}} = (1-\sqrt{2}, 3\sqrt{2}) - (1, 2) = (-\sqrt{2}, 3\sqrt{2}-2) = (-1.41, 2.24)$
> [!NOTE]
> **Answer**
>
> $\tilde{\bf{q}} - \tilde{\bf{p}} = (-\sqrt{2}, 3\sqrt{2}-2) $

2. What is the point defined wrt $\v{\bf{f}}$ from adding $\bf{v}'$ to $\tilde{\bf{p}}$?

FORMULA to transform wrt $\v{\bf{f}}$: $p' = (p'-f_O') \cdot f_x', (p'-f_O') \cdot f_y'$ \
$\tilde{\bf{p}'}=  ((1, 2) - (1, 0)) \cdot (\sqrt{2}/2, \sqrt{2}/2),  ((1, 2) - (1, 0)) \cdot (-\sqrt{2}/2, \sqrt{2}/2) = (0, 2) \cdot (\sqrt{2}/2, \sqrt{2}/2), (0, 2) \cdot (-\sqrt{2}/2, \sqrt{2}/2) = (\sqrt{2}, \sqrt{2})$ \
$\bf{v}' + \tilde{\bf{p}}' = (1, 0) + (\sqrt{2} + 1, \sqrt{2}) = (\sqrt{2} + 1, \sqrt{2}) = (2.41, 1.41)$
> [!NOTE]
> **Answer**
>
> $\bf{v}' + \tilde{\bf{p}}' = (\sqrt{2} + 1, \sqrt{2}) $

3. What is the point defined wrt the world from adding $\bf{v}'$ to $\tilde{\bf{p}}$?

FORMULA to transform wrt world: $\v = v'_x \hat\f'_x + v'_y \hat\f'_y$ \
$\tilde{\bf{v}}= (1)(\sqrt{2}/2, \sqrt{2}/2) + (0)(-\sqrt{2}/2, \sqrt{2}/2) = (\sqrt{2}/2, \sqrt{2}/2) + (0, 0) = (\sqrt{2}/2, \sqrt{2}/2) = (0.707, 0.707)$ \
$\tilde{\bf{v}} + \tilde{\bf{p}} = (\sqrt{2}/2, \sqrt{2}/2) + (1, 2) = (1+\sqrt{2}/2, 2+\sqrt{2}/2)$
> [!NOTE]
> **Answer**
>
> $\tilde{\bf{v}} + \tilde{\bf{p}} = (1+\sqrt{2}/2, 2+\sqrt{2}/2) $


### Problem 4: Surface Parameters

For the following problems, suppose that each surface is defined wrt to the local frame $\v{\bf{f}}$ below, centered at the origin of the local frame, and aligned to the local major axes.

$$
    \v{\bf{f}} = \left\{\,\begin{array}{l}
        \tilde{\bf{f}}_o     = (1,1,1) \\
        \^{\bf{f}}_x = (0,1,0) \\
        \^{\bf{f}}_y = (-1,0,0) \\
        \^{\bf{f}}_z = (0,0,1)
    \end{array}\right.
$$


1. Find the point on a plane parameterized by $(u,v) = (1,0.5)$.  The point must be wrt the world frame.

FORMULA: $\tilde\p(u,v) =  \tilde\c + u \* \hat\u + v \* \hat\v$ \
$\tilde{p}(1, 0.5) = (1, 1, 1) + (0, 1, 0)(1) + (-1, 0, 0)(0.5) = (1, 1, 1) + (0, 1, 0) + (-0.5, 0, 0) = (0.5, 2, 1)$
> [!NOTE]
> **Answer**
>
> $\tilde{p}'(1, 0.5) = (0.5, 2, 1)$

2. Find the point on a unit sphere (radius $r=1$) parameterized by $(\theta,\phi)=(\pi/2,0)$  The point must be wrt the world frame.

FORMULA: $\tilde\p(\theta,\phi) = r \* \left( \cos \phi \sin \theta, \sin \phi \sin \theta, \cos \theta \right)$  (center is taken out here since it is accounted for in the world transform function)
$\tilde\p(\pi/2,0) = 1 \* ((cos0)(sin\pi/2),(sin0)(sin\pi/2),(cos\pi/2)) =(1, 0, 0)$ \
Transform to world coordinates: $\tilde\p = \tilde\f'_o + p'_x \hat\f'_x + p'_y \hat\f'_y + p'_z \hat\f'_z$ \
$$\tilde\p(2, 1, 1) = (1, 1, 1) + (1)(0, 1, 0) + (0)(-1, 0, 0) + (0)(0, 0, 1)  = (1, 1, 1) + (0, 1, 0) = (1, 2, 1)
$\tilde\p(\pi/2,0)` = 
> [!NOTE]
> **Answer**
>
> $\tilde\p(\pi/2,0) = (1, 2, 1)$


3. Find the point on a triangle parameterized by $(\alpha,\beta) = (0.2, 0.4)$, where the three triangle points (defined wrt to the local frame) are $\tilde{\bf{a}} = (1,0,0)$, $\tilde{\bf{b}} = (0,1,0)$, $\tilde{\bf{c}} = (0,0,0)$.  The point must be wrt the world frame.

FORMULA: $\tilde\p(\alpha,\beta) = \alpha (\tilde\a-\tilde\c) + \beta (\tilde\b-\tilde\c) + \tilde\c$ \
$\tilde\p(0.2,0.4) = 0.2((1, 0, 0) - (0, 0, 0)) + 0.4((0, 1, 0) - (0, 0, 0)) + (0, 0, 0) = 0.2(1, 0, 0) + 0.4(0, 1, 0) = (0.2, 0, 0) + (0, 0.4, 0) = (0.2, 0.4, 0)$ \
Transform to world coordinates: $\tilde\p = \tilde\f'_o + p'_x \hat\f'_x + p'_y \hat\f'_y + p'_z \hat\f'_z$ \
$\tilde\p(0.2, 0.4, 0) = (1, 1, 1) + (0.2)(0, 1, 0) + (0.4)(-1, 0, 0) + (0)(0, 0, 1) = (1, 1, 1) + (0, 0.2, 0) + (-0.4, 0, 0) = (0.6, 1.2, 1)
> [!NOTE]
> **Answer**
>
> $\tilde\p(0.2,0.4) = (0.6, 1.2, 1)$


## Resources used

Referred to lecture slides. Used Desmos to visualize the different frames and where vectors/points fell on them.

