from math import *


def rotate(point, world_x, world_y):
    angle_x = acos(world_x[0]) #get angle of x axis
    angle_y = asin(world_y[1]) #get angle of y axis
    return point[0] * cos(angle_x), point[1] * sin(angle_y)

def transform(x, y, world_origin_x, world_origin_y):
    return x + world_origin_x, y + world_origin_y

def translate(point, world_x, world_y, world_origin):
    new_point = (point[0], point[1])
    new_point = rotate(new_point, world_x, world_y)
    new_point = transform(new_point[0], new_point[1], world_origin[0], world_origin[1])
    return new_point


print(translate((2, 4), (sqrt(2)/2, sqrt(2)/2,), (-sqrt(2)/2, sqrt(2)/2), (1,0)))