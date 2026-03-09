
include <../lib/distributors.scad>
include <../lib/math.scad>

$overlap = .01;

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
    seg_index=-1 // optional debug: which prism_stack segment (if any) originated this call
) {
    // for a prism with no extra geometry, make a two planes and hull them, then remove the planes afterwards.

    // The smaller of the two planes will be inside the final shape (or both, if there is no slope)
    // The larger one will be outside the hull and be removed.

    _cube_height = 0.1;

    echo(str((extra_bottom / tan(90-angle) * 2 > 0) ? "Growing" : "Shrinking" , " bottom by ", abs(extra_bottom / tan(90-angle) * 2), " to ", base[0] - extra_bottom / tan(90-angle) * 2));
    echo(str((extra_bottom + extra_top) / tan(90-angle) * 2 > 0 ? "Growing" : "Shrinking" , " top by ", abs((extra_bottom + extra_top) / tan(90-angle) * 2), " to ", base[0] + (extra_bottom + extra_top) / tan(90-angle) * 2));

    // compute the two footprint planes without clamping.  if the subtraction
    // produces a non-positive dimension, that indicates an error in the caller’s
    // geometry calculations; we will warn about it further down rather than
    // concealing the problem.
    _base = [
        base[0] - extra_bottom / tan(90-angle) * 2,
        base[1] - extra_bottom / tan(90-angle) * 2
    ];

    // chamfer can also go negative when callers subtract wall_thickness; warn
    // instead of silently fixing it.
    _zchamfer = zchamfer;
    if (_zchamfer < 0) {
        echo("Warning: zchamfer < 0 (", _zchamfer, ") — check wall_thickness calculations");
    }
    if (_zchamfer > (min(_base[0], _base[1]) / sqrt(2))) {
        echo("Chamfer is too large for the given base size");
        echo(str("Given chamfer size ", _zchamfer, " but max is ", min(_base[0], _base[1]) / sqrt(2)));
    }

    // top footprint should be offset from the *adjusted* bottom plane
    // (_base), not the original caller-supplied base.  previously we used
    // `base` which meant the two planes drifted apart when extras were
    // nonzero (visible with large $overlap).  correct formula:
    top = [
        _base[0] + (height + extra_bottom + extra_top) / tan(90-angle) * 2,
        _base[1] + (height + extra_bottom + extra_top) / tan(90-angle) * 2
    ];

    // optional debug: show the actual bottom and top planes that will be
    // used, especially when extras are non-zero.  previously `top` was
    // calculated from the original base which hid the shrinkage of the bottom.
    if (seg_index >= 0 || extra_bottom != 0 || extra_top != 0) {
        echo("rect_prism debug seg", seg_index,
             "input base", base,
             "adjusted base", _base,
             "effective top", top,
             "angle", angle,
             "height", height,
             "extra", extra_bottom, "/", extra_top);
    }

    // complain if either plane has a non‑positive dimension
    if (_base[0] <= 0 || _base[1] <= 0) echo(
        "rect_prism: base plane non-positive", _base,
        seg_index >= 0 ? str("segment", seg_index) : "",
        "input base", base, "angle", angle,
        "extra_bottom", extra_bottom, "extra_top", extra_top
    );
    if (top[0] <= 0 || top[1] <= 0) echo(
        "rect_prism: top plane non-positive", top,
        seg_index >= 0 ? str("segment", seg_index) : "",
        "input base", base, "angle", angle,
        "extra_bottom", extra_bottom, "extra_top", extra_top
    );

    // if there is no slope, we don't need to subtract anything
    down(extra_bottom)
    if (angle == 0) {
        hull() {
            translate([0, 0,_cube_height / 2]) {
                zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
            }
            translate([0, 0, height - _cube_height/2 + extra_bottom + extra_top]) {
                zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=_zchamfer);
            }
        }
    } else if (angle > 0) { // top plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0,_cube_height / 2]) {
                    zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
                }
                translate([0, 0, height + _cube_height/2 + extra_bottom + extra_top]) {
                    zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=_zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, height + _cube_height/2 + extra_bottom + extra_top + $overlap * 2]) {
                cube([top[0] + $overlap, top[1] + $overlap, _cube_height + $overlap], center=true);
            }
        }
    } else { // bottom plane is larger, so it will be the one removed after the hull
        difference() {
            hull() {
                translate([0, 0, -_cube_height / 2]) {
                    zchamfered_cube(size=[_base[0], _base[1], _cube_height], chamfer=_zchamfer);
                }
                translate([0, 0, height - _cube_height/2 + extra_bottom + extra_top]) {
                    zchamfered_cube(size=[top[0], top[1], _cube_height], chamfer=_zchamfer);
                }
            }
            // remove the extra material from the hull
            translate([0, 0, -_cube_height/2 - $overlap * 2]) {
                cube(size=[_base[0] + $overlap, _base[1] + $overlap, _cube_height + $overlap], center=true);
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
    seg_index=-1
) {
    // determine how much solid floor to leave; callers can pass `true` to mean
    // “use the full wall thickness”, or supply an explicit number.  clamp the
    // result so that we never ask for a floor thicker than the prism itself –
    // previously that could produce a negative height on the subtraction
    // prism and confuse the hull logic.
    _solid_floor_height = min(height, (solid_floor == false ? 0 : (solid_floor == true ? wall_thickness : solid_floor)));
    
    // compute the outer footprint after applying the bottom extra; this is
    // the same calculation rect_prism will do internally, and we need it so
    // that the inner cut is derived from the same plane.
    function outer_adjusted(b, eb) = [
        b[0] - eb / tan(90-angle) * 2,
        b[1] - eb / tan(90-angle) * 2
    ];

    // outer prism is always drawn; we always attempt the inner cut but warn
    // if the resulting base is invalid.
    difference() {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer,
            extra_top=extra_top,
            extra_bottom=extra_bottom
        );

        // start with the adjusted outer base (after extras)
        _outer = outer_adjusted(base, extra_bottom);

        if (_solid_floor_height > 0) {
            // when there's a solid floor we're effectively pushing the inner
            // prism up by that many mm; the floor itself behaves like an
            // extra_bottom for the inner cut.
            _inner = [
                _outer[0] - wall_thickness * 2
                             + _solid_floor_height / tan(90-angle) * 2,
                _outer[1] - wall_thickness * 2
                             + _solid_floor_height / tan(90-angle) * 2
            ];
            if (_inner[0] <= 0 || _inner[1] <= 0) {
                echo("Warning: hollow_rect_prism inner base <=0", _inner,
                     "outer", _outer,
                     seg_index >= 0 ? str("segment", seg_index) : "",
                     "wall_thickness", wall_thickness,
                     "solid_floor", _solid_floor_height,
                     "angle", angle);
            }
            up(_solid_floor_height)
            rect_prism(
                base=_inner,
                angle=angle,
                height=height - _solid_floor_height + $overlap,
                zchamfer=zchamfer - wall_thickness / sqrt(2),
                extra_top=$overlap,
                extra_bottom=extra_bottom,
                seg_index=seg_index
            );
        } else {
            _inner = [
                _outer[0] - wall_thickness * 2,
                _outer[1] - wall_thickness * 2
            ];
            if (_inner[0] <= 0 || _inner[1] <= 0) {
                echo("Warning: hollow_rect_prism inner base <=0", _inner,
                     "outer", _outer,
                     seg_index >= 0 ? str("segment", seg_index) : "",
                     "wall_thickness", wall_thickness,
                     "overlap", $overlap,
                     "angle", angle);
            }
            down($overlap)
            rect_prism(
                base=_inner,
                angle=angle,
                height=height + $overlap * 2,
                zchamfer=zchamfer - wall_thickness / sqrt(2),
                extra_top=$overlap,
                extra_bottom=$overlap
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
    seg_index=-1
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
            seg_index=seg_index
        );
    } else {
        rect_prism(
            base=base,
            angle=angle,
            height=height,
            zchamfer=zchamfer,
            extra_top=extra_top,
            extra_bottom=extra_bottom,
            seg_index=seg_index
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
    extra_bottom=0   // additional downward extension on first segment
) {
    // dump the parameters when they look bad; this makes it easier to
    // catch “mystery” bases such as [10.8, 0.1] that are coming from the
    // caller rather than from trig inside this module.  also report any
    // nonzero extra_bottom, since that's a relatively unusual parameter.
    if (base[0] <= 0 || base[1] <= 0) {
        echo("prism_stack called with non-positive base", base,
             "segments", segments);
    }
    if (base[0] < wall_thickness*2 || base[1] < wall_thickness*2) {
        echo("prism_stack: input base smaller than twice wall thickness", base,
             "wall_thickness", wall_thickness);
    }
    if (extra_bottom != 0) {
        echo("prism_stack: extra_bottom provided", extra_bottom);
    }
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
    // `solid_floor` may be a boolean or a numeric value.  if it's `true` we
    // want the solid floor to be `wall_thickness` thick, otherwise we use the
    // number the caller gave.  compute a helper value now so the comprehension
    // below doesn't have to repeat the logic.
    _needed_floor = (solid_floor == true ? wall_thickness : (solid_floor == false ? 0 : solid_floor));

    // carry the required floor thickness through the segments.  each segment
    // can only contribute up to its own height, and the remainder is pushed to
    // the next one.  `prefix` is the sum of earlier heights, and `rem` is the
    // amount still to place.  the min() makes sure we never request more floor
    // than the segment actually has.
    _solid_floor_segments = (_needed_floor > 0)
        ? [ for (i = [0 : len(_segments) - 1])
                let(
                    prefix = i > 0 ? sum([for (j = [0 : i - 1]) _segments[j][0]]) : 0,
                    rem    = max(0, _needed_floor - prefix)
                )
                min(rem, _segments[i][0])
        ]
        : [for (i = [0 : len(_segments) - 1]) 0];
    // only report the floor segments if there is something to place
    if (_needed_floor > 0) echo(str("Solid floor segments: ", _solid_floor_segments));

    // TODO we could remove the extra walls added from top/bottom chamfers but that propagates through the whole file and
    // makes the trig a lot more confusing.

    // helper: compute the "top" footprint after consuming k segments
    // (k may be zero).  recursion is permitted since k is bounded by len(_segments).
    function prev_top(k) =
        k == 0
            ? [ base[0] - base_chamfer * 2, base[1] - base_chamfer * 2 ]
            : let(
                    prev = prev_top(k-1),
                    angle_j = _segments[k-1][1],
                    height_j = _segments[k-1][0],
                    extra_bot_j = ((k-1) == 0 ? 0 : $overlap),
                    extra_top_j = ((k-1) == len(_segments)-1 ? 0 : $overlap)
               )
               [ prev[0]
                   - extra_bot_j / tan(90-angle_j) * 2
                   + (height_j + extra_bot_j + extra_top_j) / tan(90-angle_j) * 2,
                 prev[1]
                   - extra_bot_j / tan(90-angle_j) * 2
                   + (height_j + extra_bot_j + extra_top_j) / tan(90-angle_j) * 2
               ];

    union() {
        // extras: apply provided extra_bottom only to first segment; other
        // segments use overlap.  topmost segment does not receive a top extra.
        for (i = [0 : len(_segments) - 1]) {
            angle_i  = _segments[i][1];
            height_i = _segments[i][0];
            _extra_bottom = (i == 0) ? extra_bottom : $overlap;
            _extra_top    = (i == len(_segments)-1) ? 0 : $overlap;

            // compute current base from previous top
            _prev_top = prev_top(i);
            _seg_base = [
                _prev_top[0] - _extra_bottom / tan(90 - angle_i) * 2,
                _prev_top[1] - _extra_bottom / tan(90 - angle_i) * 2
            ];

            if (_seg_base[0] <= 0 || _seg_base[1] <= 0) {
                echo("Warning: prism_stack computed segment base <=0", i,
                     "seg_base", _seg_base,
                     "prev_top", _prev_top,
                     "extra_bottom", _extra_bottom,
                     "angle", angle_i);
            }
            if (_seg_base[0] < wall_thickness*2 || _seg_base[1] < wall_thickness*2) {
                echo("Warning: segment", i, "base", _seg_base,
                     "is smaller than 2*wall_thickness", wall_thickness);
            }

            // debug output when something is odd
            _has_issue = (height_i <= 0) || (_seg_base[0] <= 0) || (_seg_base[1] <= 0);
            if (_has_issue) {
                echo("prism_stack: problem segment", i,
                     "seg_height", height_i,
                     "angle", angle_i,
                     "orig_base", base,
                     "seg_base", _seg_base,
                     "prev_top", _prev_top,
                     "extra", _extra_bottom, "/", _extra_top,
                     "solid_floor", _solid_floor_segments[i]);
            }

            // compute vertical offset: lower interior segments by one overlap
            // (topmost and bottommost stay in place).  this is equivalent to
            // subtracting `$overlap` only when 0<i<last.
            _n = len(_segments) - 1;
            _height = (i > 0)
                ? sum([for (j = [0 : i - 1]) _segments[j][0]])
                  - ((i > 0 && i < _n) ? $overlap : 0)
                : 0;
            up(_height)
            hollowable_rect_prism(
                base=_seg_base,
                angle=angle_i,
                height=height_i,
                wall_thickness=wall_thickness,
                zchamfer=zchamfer,
                solid_floor=_solid_floor_segments[i],
                hollow=hollow,
                extra_bottom=_extra_bottom,
                extra_top=_extra_top
            );
        }
    }
}