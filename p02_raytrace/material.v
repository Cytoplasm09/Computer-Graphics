module main

import math
import gfx.maths { Direction, Frame }
import gfx.colors { Color }

// Compute reflectance of material using Blinn-Phong BRDF given view and light directions and intersection frame
// note: anisotropic materials will take frame.x and frame.y into account
//       ex: see [Anisotropic Phong BRDF](https://www.irisa.fr/prive/kadi/Lopez/ashikhmin00anisotropic.pdf)
//       ex: see [Ward BRDF](https://www.graphics.cornell.edu/pubs/2005/Wal05.pdf)
// note: view and light directions could be passed wrt intersection frame, then frame would not need to be passed!
fn compute_material_brdf(material Material, v_direction Direction, l_direction Direction, frame Frame) Color {
	/*
        frame.z is normal at point of intersection
        compute half direction as direction half-way between light and view directions
        return sum of kd and ks scaled by (normal dot half direction)^specular_n
    */

	// compute half direction as direction half-way between light and view directions
	half_direction := l_direction.average(v_direction)

	return material.kd + (material.ks).scale(math.pow(frame.z.dot(half_direction), material.n))
}
