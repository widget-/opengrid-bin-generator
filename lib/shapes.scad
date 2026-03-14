
include <../lib/distributors.scad>
include <../lib/math.scad>



/** Chamfered square */
module zchamfered_cube(size=[0, 0, 0], chamfer=0) {
    // callers should never ask for zero or negative sizes; we warn here so
    // the failure is visible.  do **not** early-exit – let the invalid input
    // propagate so OpenSCAD itself reports the problem.
    if (size[0] <= 0 || size[1] <= 0 || size[2] <= 0) {
        echo("Warning: zchamfered_cube called with non-positive size", size, "chamfer", chamfer);
    }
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
    zchamfer=0,
    extra_top=0,
    extra_bottom=0,
    extra_debug=""
) {
    // for a prism with no extra geometry, make a two planes and hull them, then remove the planes afterwards.

    // The smaller of the two planes will be inside the final shape (or both, if there is no slope)
    // The larger one will be outside the hull and be removed.

    _cube_height = 0.1;

    // debug: previously printed growth/shrink amounts for overlap – removed

    // compute the two footprint planes without clamping.  if the subtraction
    // produces a non-positive dimension, that indicates an error in the caller’s
    // geometry calculations; we will warn about it further down rather than
    // concealing the problem.
    _base = [
        base[0] - extra_bottom * tan(angle) * 2,
        base[1] - extra_bottom * tan(angle) * 2
    ];
    if (extra_bottom != 0)
        echo(str("extra_bottom = ", extra_bottom,"; base = ", base[0], "; offset = ", _base[0] - base[0]));

    // chamfer can also go negative when callers subtract wall_thickness; warn
    // instead of silently fixing it.
    _zchamfer = zchamfer;
    if (_zchamfer < 0) {
        echo("Warning: zchamfer < 0 (", _zchamfer, ") — check wall_thickness calculations");
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }
    if (_zchamfer > (min(_base[0], _base[1]) / sqrt(2))) {
        echo("Chamfer is too large for the given base size");
        echo(str("Given chamfer size ", _zchamfer, " but max is ", min(_base[0], _base[1]) / sqrt(2)));
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }

    // top footprint should be offset from the normal bottom plane
    // (base) and only grows by the portion of the segment that protrudes
    // upward (extra_top).
    _top = [
        base[0] + height * tan(angle) * 2 + extra_top * tan(angle) * 2,
        base[1] + height * tan(angle) * 2 + extra_top * tan(angle) * 2
    ];

    // complain if either plane has a non‑positive dimension
    if (_base[0] <= 0 || _base[1] <= 0) {
        echo(
            "rect_prism: base plane non-positive", _base,
            "input base", base, "angle", angle,
            "extra_bottom", extra_bottom, "extra_top", extra_top
        );
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }
    if (_top[0] <= 0 || _top[1] <= 0) {
        echo(
            "rect_prism: top plane non-positive", _top,
            "input base", base, "angle", angle,
            "extra_bottom", extra_bottom, "extra_top", extra_top
        );
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }

    // if there is no slope, we don't need to subtract anything
    down(extra_bottom)
    if (angle == 0) {
        hull() {
            translate([0, 0,_cube_height / 2]) {
                zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
            }
            translate([0, 0, height - _cube_height/2 + extra_bottom + extra_top]) {
                zchamfered_cube(size=[_top[0], _top[1], _cube_height], chamfer=_zchamfer);
            }
        }
    } else if (angle > 0) { // top plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0,_cube_height / 2]) {
                    zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
                }
                translate([0, 0, height + _cube_height/2 + extra_bottom + extra_top]) {
                    zchamfered_cube(size=[_top[0], _top[1], _cube_height], chamfer=_zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, height + _cube_height/2 + extra_bottom + extra_top]) {
                cube([_top[0], _top[1], _cube_height], center=true);
            }
        }
    } else { // bottom plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0, -_cube_height / 2]) {
                    zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
                }
                translate([0, 0, height - _cube_height/2 + extra_bottom + extra_top]) {
                    zchamfered_cube(size=[_top[0], _top[1], _cube_height], chamfer=_zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, -_cube_height/2]) {
                cube(size=[_base[0], _base[1], _cube_height], center=true);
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
    solid_floor=false,
    extra_top=0,
    extra_bottom=0,
    extra_debug=""
) {
    // determine how much solid floor to leave; callers can pass `true` to mean
    // “use the full wall thickness”, or supply an explicit number.  clamp the
    // result so that we never ask for a floor thicker than the prism itself –
    // previously that could produce a negative height on the subtraction
    // prism and confuse the hull logic.
    _solid_floor_height = min(height, (solid_floor == false ? 0 : (solid_floor == true ? wall_thickness : solid_floor)));

    // outer prism is always drawn; we always attempt the inner cut but warn
    // if the resulting base is invalid.
    difference() {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer,
            extra_top=extra_top,
            extra_bottom=extra_bottom,
            extra_debug=str("[Outer prism] ", extra_debug)
        );

        if (_solid_floor_height > 0) {
            // inner cut for solid floor: base shifted inward by wall thickness,
            // no vertical offset; height reduced by floor because the outer
            // prism already moved up.
            _inner = [
                base[0] - wall_thickness * 2,
                base[1] - wall_thickness * 2
            ];
            if (_inner[0] <= 0 || _inner[1] <= 0) {
                echo("Warning: hollow_rect_prism inner base <=0", _inner,
                     "outer", base,
                     "wall_thickness", wall_thickness,
                     "solid_floor", _solid_floor_height,
                     "angle", angle);
            }
            up(_solid_floor_height)
            rect_prism(
                base=_inner,
                angle=angle,
                height=height - _solid_floor_height,
                zchamfer=zchamfer - wall_thickness / sqrt(2),
                extra_top=extra_top+.2,
                extra_bottom=extra_bottom+.2,
                extra_debug=str("[Inner prism for solid floor] ", extra_debug)
            );
        } else {
            _inner = [
                base[0] - wall_thickness * 2,
                base[1] - wall_thickness * 2
            ];
            if (_inner[0] <= 0 || _inner[1] <= 0) {
                echo("Warning: hollow_rect_prism inner base <=0", _inner,
                     "outer", base,
                     "wall_thickness", wall_thickness,
                     "overlap (unused)", 0,
                     "angle", angle);
            }
            // no vertical shift: match outer prism's position exactly
            rect_prism(
                base=_inner,
                angle=angle,
                height=height,
                zchamfer=zchamfer - wall_thickness / sqrt(2),
                extra_top=extra_top+.2,
                extra_bottom=extra_bottom+.2,
                extra_debug=str("[Inner prism for hollow] ", extra_debug)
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
    hollow=false,
    extra_top=0,
    extra_bottom=0,
    extra_debug=""
) {
    if (hollow) {
        hollow_rect_prism(
            base=base,
            angle=angle,
            height=height,
            wall_thickness=wall_thickness,
            zchamfer=zchamfer,
            solid_floor=solid_floor,
            extra_top=extra_top,
            extra_bottom=extra_bottom,
            extra_debug=str("[Hollow prism] ", extra_debug)
        );
    } else {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer,
            extra_top=extra_top,
            extra_bottom=extra_bottom,
            extra_debug=str("[Outer prism] ", extra_debug)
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
    *     `true` makes it the same thickness as `wall_thickness`; a positive
    *     number uses that explicit thickness.
    * - hollow: if the stack should be hollow
    * - extra_bottom: amount the first segment extends downward (overlaps
    *     its predecessor).  defaults to 0, rarely used but useful for
    *     clipping into an existing surface.
    */
module prism_stack(
    base=[0,0],
    segments=[[]],
    wall_thickness=1,
    zchamfer=0,
    base_chamfer=0,
    top_chamfer=0,
    solid_floor=false,
    hollow=true,
    extra_bottom=0,   // additional downward extension on first segment
    extra_debug=""
) {
    // dump the parameters when they look bad; this makes it easier to
    // catch “mystery” bases such as [10.8, 0.1] that are coming from the
    // caller rather than from trig inside this module.  also report any
    // nonzero extra_bottom, since that's a relatively unusual parameter.
    if (base[0] <= 0 || base[1] <= 0) {
        echo("prism_stack called with non-positive base", base,
             "segments", segments);
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }
    if (base[0] < wall_thickness*2 || base[1] < wall_thickness*2) {
        echo("prism_stack: input base smaller than twice wall thickness", base,
             "wall_thickness", wall_thickness);
        if (extra_debug != "") {
            echo(str("Extra debug: ", extra_debug));
        }
    }
    // Add base_chamfer and top_chamfer as additional prisms if they are set
    // This is a list of [height, angle] pairs that will be processed by the existing hull logic, so the chamfers will be properly blended with the rest of the shape without needing special logic in this module.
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
    // `solid_floor` may be a boolean or a numeric value.  if it's `true` we
    // want the solid floor to be `wall_thickness` thick, otherwise we use the
    // number the caller gave.  compute a helper value now so the comprehension
    // below doesn't have to repeat the logic.

    // prefix sum of heights: prefix(n) == sum of _segments[0..n-1][0]
    function prefix(n) = n <= 0 ? 0 : prefix(n-1) + _segments[n-1][0];
    _needed_floor = (solid_floor == true ? wall_thickness : (solid_floor == false ? 0 : solid_floor));

    // carry the required floor thickness through the segments.  each segment
    // can only contribute up to its own height, and the remainder is pushed to
    // the next one.  `prefix` is the sum of earlier heights, and `rem` is the
    // amount still to place.  the min() makes sure we never request more floor
    // than the segment actually has.
    _solid_floor_segments = (_needed_floor > 0)
        ? [ for (i = [0 : len(_segments) - 1])
                let(
                    pref = prefix(i),
                    rem  = max(0, _needed_floor - pref)
                )
                min(rem, _segments[i][0])
          ]
        : [for (i = [0 : len(_segments) - 1]) 0];
    // only report the floor segments if there is something to place
    if (_needed_floor > 0) echo(str("Solid floor segments: ", _solid_floor_segments));

    // TODO we could remove the extra walls added from top/bottom chamfers but that propagates through the whole file and
    // makes the trig a lot more confusing.

    // debug expected segment sizes with the extras applied, since that's where the hull logic can produce unexpected results.
    for (i = [0 : len(_segments) - 1]) {
        _height = _segments[i][0];
        _angle = _segments[i][1];
        _extra_bottom = (i == 0 ? extra_bottom : $overlap);
        _extra_top = (i == len(_segments) - 1 ? 0 : $overlap);
        _base = (i == 0 ? base : [
            base[0] + sum([for(j=[0:i - 1]) _segments[j][0] * tan(_segments[j][1]) * 2]),
            base[1] + sum([for(j=[0:i - 1]) _segments[j][0] * tan(_segments[j][1]) * 2])
        ]);
        echo(str("Segment ", i, ": height ", _height, " angle ", _angle));
        echo(str("    Normal   base size [", _base[0], ", ", _base[1], "], bottom offset ", _extra_bottom * tan(_angle)));
        echo(str("    Adjusted base size [", _base[0] + _extra_bottom * tan(_angle) * 2, ", ", _base[1] + _extra_bottom * tan(_angle) * 2, "]"));
        echo(str("    Normal   top size [", _base[0] + _height * tan(_angle) * 2, ", ", _base[1] + _height * tan(_angle) * 2, "], top offset ", _extra_top));
        echo(str("    Adjusted top size [", _base[0] + _height * tan(_angle) * 2 - _extra_top * tan(_angle) * 2, ", ", _base[1] + _height * tan(_angle) * 2 - _extra_top * tan(_angle) * 2, "]"));
    }

    union() {
        // extras: apply provided extra_bottom only to first segment; other
        // segments use overlap.  topmost segment does not receive a top extra.
        for (i = [0 : len(_segments) - 1]) {
            angle_i  = _segments[i][1];
            height_i = _segments[i][0];
            base_i = i == 0 ? base : [
                base[0] + sum([for(j = [0 : i - 1]) (_segments[j][0] * tan(_segments[j][1]) * 2 )]),
                base[1] + sum([for(j = [0 : i - 1]) (_segments[j][0] * tan(_segments[j][1]) * 2 )])
            ];

            _extra_bottom = (i == 0 ? extra_bottom : $overlap);
            _extra_top    = (i == len(_segments) - 1 ? 0 : $overlap);

            if (_segments[i][0] <= 0 || _segments[i][1] <= 0) {
                echo("Warning: prism_stack computed segment base <=0", i,
                     "seg_base", _segments[i],
                     "extra_bottom", _extra_bottom,
                     "angle", angle_i);
                if (extra_debug != "") {
                    echo(str("Extra debug: ", extra_debug));
                }
            }
            if (_segments[i][0] < wall_thickness*2 || _segments[i][1] < wall_thickness*2) {
                echo("Warning: segment", i, "base", _segments[i],
                     "is smaller than 2*wall_thickness", wall_thickness);
                if (extra_debug != "") {
                    echo(str("Extra debug: ", extra_debug));
                }
            }

            // debug output when something is odd
            _has_issue = (height_i <= 0) || (_segments[i][0] <= 0) || (_segments[i][1] <= 0);
            if (_has_issue) {
                echo("prism_stack: problem segment", i,
                     "seg_height", height_i,
                     "angle", angle_i,
                     "orig_base", base,
                     "seg_base", _segments[i],
                     "extra", _extra_bottom, "/", _extra_top,
                     "solid_floor", _solid_floor_segments[i]);
                if (extra_debug != "") {
                    echo(str("Extra debug: ", extra_debug));
                }
            }
            
            // compute vertical offset: lower interior segments by one overlap
            // (topmost and bottommost stay in place).  this is equivalent to
            // vertical offset is simply the sum of earlier heights; no overlap
            _height = (i > 0) ? prefix(i) : 0;
            up(_height)
            color(_debug_colors[i % len(_debug_colors)])
            hollowable_rect_prism(
                base=base_i,
                angle=angle_i,
                height=height_i,
                wall_thickness=wall_thickness,
                zchamfer=zchamfer,
                solid_floor=_solid_floor_segments[i],
                hollow=hollow,
                extra_bottom=_extra_bottom,
                extra_top=_extra_top,
                extra_debug=str("[Stack segment ", i, "] ", extra_debug)
            );

        }
    }
}