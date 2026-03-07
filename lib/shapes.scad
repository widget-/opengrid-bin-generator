
include <../lib/distributors.scad>
include <../lib/math.scad>

/** Chamfered square */
module zchamfered_cube(size=[0, 0, 0], chamfer=0) {
    if (chamfer > 0) {
        hull() {
            for (x=[-1, 1], y=[-1, 1]) {
                translate([
                    x * max(0, (size[0]/2 - chamfer)),
                    y * max(0, (size[1]/2 - chamfer)),
                    0
                ])
                cylinder(r=chamfer, h=size[2], $fn=4, center=true);
            }
        }
    } else {
        cube(size=size, center=true);
    }
}

/**
    * Rectangular prism
    * - base: the size of the base of the prism
    * - angle: the angle of the slope of the sides, in degrees.
    * - height: the height of the prism
    * - zchamfer: the size of the chamfer on the vertical edges.
    * - base_chamfer: the size of the chamfer on the bottom edges.
    * - top_chamfer: the size of the chamfer on the top edges.
    * - cut: extend slightly in both directions, for differencing
    */
module rect_prism(
    base=[0,0],
    angle=0, 
    height=1, 
    zchamfer=0
) {
    // Check that the chamfer is valid to begin with
    if (zchamfer > min(base[0], base[1]) / sqrt(2)) {
        echo("Chamfer is too large for the given base size");
    }


    // for a prism with no extra geometry, make a two planes and hull them, then remove the planes afterwards.

    // The smaller of the two planes will be inside the final shape (or both, if there is no slope)
    // The larger one will be outside the hull and be removed.

    $overlap = 0.1; // to make sure the planes intersect and hull works correctly
    _cube_height = .1;

    top = [base[0] + height / tan(90-angle) * 2, base[1] + height / tan(90-angle) * 2];

    // if there is no slope, we don't need to subtract anything
    if (angle == 0) {
        hull() {
            translate([0, 0,_cube_height / 2]) {
                zchamfered_cube(size=[base[0], base[1], _cube_height], chamfer=zchamfer);
            }
            translate([0, 0, height - _cube_height/2]) {
                zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=zchamfer);
            }
        }
    } else if (angle > 0) { // top plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0,_cube_height / 2]) {
                    zchamfered_cube(size=[base[0], base[1], _cube_height], chamfer=zchamfer);
                }
                translate([0, 0, height + _cube_height/2]) {
                    zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, height + _cube_height/2 + $overlap * 2]) {
                cube([top[0] + $overlap, top[1] + $overlap, _cube_height + $overlap], center=true);
            }
        }
    } else { // bottom plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0, -_cube_height / 2]) {
                    zchamfered_cube(size=[base[0], base[1], _cube_height], chamfer=zchamfer);
                }
                translate([0, 0, height - _cube_height/2]) {
                    zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, -_cube_height/2 - $overlap * 2]) {
                cube(size=[base[0] + $overlap, base[1] + $overlap, _cube_height + $overlap], center=true);
            }
        }
    }
}

module hollow_rect_prism(
    base=[0,0],
    angle=0,
    height=1,
    wall_thickness=1,
    zchamfer=0,
    solid_floor=false
) {
    $overlap = 1;
    // _solid_floor_height = (solid_floor == true) ? wall_thickness : solid_floor > 0 ? solid_floor : 0;
    _solid_floor_height = (solid_floor == false ? 0 : (solid_floor == true ? wall_thickness : solid_floor));
    difference() {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer
        );
        if (_solid_floor_height > 0) {
            up(_solid_floor_height)
            rect_prism(
                base=[
                    base[0] - wall_thickness * 2 + _solid_floor_height / tan(90-angle) * 2,
                    base[1] - wall_thickness * 2 + _solid_floor_height / tan(90-angle) * 2
                ],
                angle=angle,
                height=height - _solid_floor_height + $overlap,
                zchamfer=zchamfer - wall_thickness / sqrt(2)
            );
        } else {
            down($overlap)
            rect_prism(
                base=[
                    base[0] - wall_thickness * 2 - $overlap / tan(90-angle) * 2,
                    base[1] - wall_thickness * 2 - $overlap / tan(90-angle) * 2
                ],
                angle=angle,
                height=height + $overlap * 2,
                zchamfer=zchamfer - wall_thickness / sqrt(2)
            );
        }
    }
}

module hollowable_rect_prism(
    base=[0,0],
    angle=0,
    height=1,
    wall_thickness=1,
    zchamfer=0,
    solid_floor=false,
    hollow=false
) {
    if (hollow) {
        hollow_rect_prism(
            base=base,
            angle=angle,
            height=height,
            wall_thickness=wall_thickness,
            zchamfer=zchamfer,
            solid_floor=solid_floor
        );
    } else {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer
        );
    }
}

/****
    * module prism_stack()
    * - base: the size of the base of the prism
    * - segments: an array of segments.
    *     Each segment is an array containing [height, angle]
    * - wall_thickness: if hollow, the thickness of the outer wall.
    * - zchamfer: the size of the chamfer on the vertical edges.
    * - base_chamfer: the size of the chamfer on the bottom edges.
    * - top_chamfer: the size of the chamfer on the top edges.
    * - solid_floor: if hollow, leaves a solid floor at the bottom of the stack
    * - hollow: if the stack should be hollow
    */
module prism_stack(
    base=[0,0],
    segments=[[]],
    wall_thickness=1,
    zchamfer=0,
    base_chamfer=0,
    top_chamfer=0,
    solid_floor=false,
    hollow=true
) {
    // Add base_chamfer and top_chamfer as additional prisms if they are set
    _segments = concat(
        base_chamfer > 0 ? [[base_chamfer, 45]] : [],
        // remove base from first segment, top from last segment, and add them as separate segments so that the chamfers don't interact weirdly with the hull of the segments
        [
            for (i = [0 : len(segments) - 1]) 
                [
                    segments[i][0] - (i == 0 ? base_chamfer : 0) - (i == len(segments) - 1 ? top_chamfer : 0), 
                    segments[i][1]
                ]
        ],
        top_chamfer > 0 ? [[top_chamfer, -45]] : []
    );
    // Since bottom_chamfer adds a new segment that might be shorter than the solid_floor thickness
    // (wall_thickness), we might need to carry the solid_floor through multiple segments.
    _solid_floor_segments = (solid_floor == true)
        ? [for (i = [0 : len(_segments) - 1]) max(0, wall_thickness - (i > 0 ? sum([for (j = [0 : i - 1]) _segments[j][0]]) : 0))]
        : [for (i = [0 : len(_segments) - 1]) 0];
    
    // TODO we could remove the extra walls added from top/bottom chamfers but that propagates through the whole file and
    // makes the trig a lot more confusing.

    union() {
        for (i = [0 : len(_segments) - 1]) {
            _height = i > 0 ? sum([for (j = [0 : i - 1]) _segments[j][0]]) : 0;
            _base_offset_sum = i > 0 ? sum([for (j = [0 : i - 1]) _segments[j][0] / tan(90 - _segments[j][1]) * 2]) : 0;

            echo(this_height=_segments[i][0], base=[base[0] - base_chamfer * 2 + _base_offset_sum, base[1] - base_chamfer * 2 + _base_offset_sum], total_height=_height, base_offset=_base_offset_sum, solid_floor=_solid_floor_segments[i]);

            up(_height)
            hollowable_rect_prism(
                base=[
                    base[0] - base_chamfer * 2 + _base_offset_sum,
                    base[1] - base_chamfer * 2 + _base_offset_sum
                ],
                angle=_segments[i][1],
                height=_segments[i][0],
                wall_thickness=wall_thickness,
                zchamfer=zchamfer,
                solid_floor=_solid_floor_segments[i],
                hollow=hollow
            );
        }
    }
}