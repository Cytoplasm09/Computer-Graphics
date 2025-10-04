module main

import math
import gfx.maths { Point2, Vector2 }
import gfx.geo { LineSegment2i }
import gfx.colors { Color }

// Generate fractal tree as list of line segments
//     parameter        description
//    --------------- -------------------------------------------------------
//     start:          position of where the current branch starts
//     length:         length of current branch
//     direction:      direction of branch (specified in radians)
//     length_factor:  factor of shortening for each child branch
//                     ex: 0.5 --> child branches are half as long
//     spread:         how much each child branch should deviate from direction (specified in radians)
//     spread_factor:  factor of spreading for each child branch
//     count:          how many branch generations (recursion depth) we have generated so far
//     max_count:      maximum branch generations (recursion depth) to generate
fn generate_fractal_tree_helper(mut collinesegs []LineSegment2i, start Point2, length f64, direction f64, length_factor f64, spread f64, spread_factor f64, count int, max_count int) {
	/*
        compute endpoint by:
            vector = (cos(direction) * length, sin(direction) * length)
            end = start + vector
        append line segment with start and end to line_segments list
        if count less than max_count (meaning, create children branches)
            recursively call generate_fractal_tree_helper, where:
                - start parameter is end computed above                (use end for both children)
                - length parameter is length*length_factor             (use for both children)
                - direction parameter has spread added and subtracted  (1 each)
                - length_factor is passed unchanged to children
                - spread for child is spread*spread_factor             (use for both children)
                - spread_factor is passed unchanged to children
                - count parameter is increased by 1                    (use for both children)
                - max_count parameter is passed unchanged

        Note: Remember to pass collinesegs using the mut modifier when recursing, because
              generate_fractal_tree_helper will modify collinesegs!

        Note: You can append to a list using the << operator
              example: collinesegs << LineSegment2i.new(start.as_point2i(), end.as_point2i(), Color.white())

        Note: The type of start is Point2, but LineSegment2i uses Point2i.
              Either use Point2's as_point2i "method" to convert a Point2 to Point2i
              (add the Vector2 (0.5,0.5) to have each int coord centered in the pixel)
              or use LineSegment2i.new_from_point2 constructor function.

        Note: setting color for each line segment to LERP from Color.brown() to Color.green() by
                  1.0 - math.pow(1.0 - f64(count) / f64(max_count), 0.25)
              will create a more interesting colored tree
    */
	vector := Vector2{math.cos(direction) * length, math.sin(direction) * length}
	end := Point2{start.x + vector.x, start.y + vector.y}

	// LERP from Color.brown() to Color.green()
	color := Color.brown().lerp(Color.green(), 1.0 - math.pow(1.0 - f64(count) / f64(max_count),
		0.25))

	collinesegs << LineSegment2i.new_from_point2(start, end, color)

	if count < max_count {
		// Right branch
		generate_fractal_tree_helper(mut collinesegs, end, length * length_factor, direction +
			spread, length_factor, spread * spread_factor, spread_factor, count + 1, max_count)
		// Left branch
		generate_fractal_tree_helper(mut collinesegs, end, length * length_factor, direction - spread,
			length_factor, spread * spread_factor, spread_factor, count + 1, max_count)
	}
}

// kick-starts the generation of fractal trrree
fn generate_fractal_tree(start Point2, length f64, direction f64, length_factor f64, spread f64, spread_factor f64, max_count int) []LineSegment2i {
	mut collinesegs := []LineSegment2i{}
	generate_fractal_tree_helper(mut collinesegs, start, length, direction, length_factor,
		spread, spread_factor, 0, max_count)
	return collinesegs
}
