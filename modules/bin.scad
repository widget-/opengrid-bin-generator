
include <../lib/shapes.scad>
include <../lib/distributors.scad>
include <../lib/transforms.scad>
include <./snap.scad>

include <../lib/constants.scad>

/**
  * Solid body representing the volume of the inside of the bin.
  * 
  * We subtract from this to make the walls, and then also intersect to
  * create the divider walls, etc.
  */
module bin_outer_volume(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    top_chamfer = false,
    outer_chamfer = 0,
    offset = 0 // expand the outer walls by this amount
) {
    right((width - 1) * grid_spacing / 2)
    back((length - 1) * grid_spacing / 2)
    for (row=[0:width-1], col=[0:length-1]) {
        left(row * grid_spacing)
        fwd(col * grid_spacing)
        prism_stack(
            base=[snap_body_width + offset, snap_body_width + offset],
            segments=[
                [(grid_spacing - snap_body_width) / 2, 45, [undef, snap_body_chamfer_width]],
                [height - (grid_spacing - snap_body_width) / 2 + (top_chamfer ? wall_thickness : 0), 0]
            ],
            zchamfer=outer_chamfer,
            hollow=false
        );
    }

    up(wall_thickness)
    prism_stack(
        base=[
            width * grid_spacing - wall_thickness - snap_body_chamfer_width * sqrt(2) + offset * 2,
            length * grid_spacing - wall_thickness - snap_body_chamfer_width * sqrt(2) + offset * 2
        ],
        segments=[
            [wall_thickness, 45, [undef, snap_body_chamfer_width]],
            [height - wall_thickness * 2 + (top_chamfer ? wall_thickness : 0), 0]
        ],
        zchamfer=outer_chamfer,
        hollow=false
    );
}

module bin_snap_connector(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    hollow_snaps = true, // if the snaps are hollow the connector should be too
    outer_chamfer = 0, // mm
    top_chamfer = false, // if the top edge of the bin should be chamfered
    top_clips = true, // if the top edge of the bin should have clips
    snap_clip_top_offset = 2 // mm, offset for the top clip
    
) {
    
    // Effectively we want at least a little bit of clearance above the grid
    // since we have to bridge a bit. The connectors will go up one wall_thickness
    // and then bridge from that point.

    
    // how far the top notch sticks out:
    _top_clip_depth = (grid_spacing - wall_thickness * 2) / 2 - snap_body_width / 2;
    // height is the inset into the top of the bin, plus the extra chamfer along the bottom that doesn't interact with the snap clip:
    _top_clip_height = snap_clip_top_offset - _top_clip_depth + wall_thickness;


    difference() {
        bin_outer_volume(
            width=width,
            length=length,
            height=height,
            wall_thickness=wall_thickness,
            top_chamfer=top_chamfer,
            outer_chamfer=outer_chamfer,
            offset = 0
        );
        // main inner cut
        right((width - 1) * grid_spacing / 2)
        back((length - 1) * grid_spacing / 2)
        for (row=[0:width-1], col=[0:length-1]) {
            left(row * grid_spacing)
            fwd(col * grid_spacing)
            up((hollow_snaps ? 0 : (grid_spacing - snap_body_width) / 2))
            prism_stack(
                base=[
                    snap_body_width - wall_thickness * 2,
                    snap_body_width - wall_thickness * 2
                ],
                segments=hollow_snaps
                ? (top_clips
                    ? [
                        [(grid_spacing - snap_body_width) / 2, 45, [undef, snap_body_chamfer_width - wall_thickness/4]],
                        [height - (grid_spacing - snap_body_width) / 2 - _top_clip_depth - _top_clip_height, 0],
                        [_top_clip_depth, -45],
                        [_top_clip_height, 0],
                        [_top_clip_depth + wall_thickness, 45],
                        [1, 0]
                    ] : [
                        [(grid_spacing - snap_body_width) / 2, 45],
                        [height - (grid_spacing - snap_body_width) / 2 + 1, 0]
                    ]
                ) : (top_clips
                    ? [                       
                        [(grid_spacing - snap_body_width) / 2, 45, [undef, snap_body_chamfer_width - wall_thickness/4]],
                        [height - (grid_spacing - snap_body_width) - _top_clip_depth - _top_clip_height, 0],
                        [_top_clip_depth, -45],
                        [_top_clip_height, 0],
                        [_top_clip_depth + wall_thickness, 45],
                        [1, 0]
                    ] : [
                        [(grid_spacing - snap_body_width) / 2, 45, [undef, snap_body_chamfer_width - wall_thickness/4]],
                        [height - (grid_spacing - snap_body_width) / 2, 0],
                    ]
                ),
                wall_thickness=wall_thickness,
                zchamfer=corner_wing_chamfer - wall_thickness/sqrt(2),
                hollow=false,
                solid_floor=false,
                extra_bottom=0
            );
        }
        // cut inner "hull"
        up((grid_spacing - snap_body_width) / 2) // top of bridge section
        prism_stack(
            base=[
                width * grid_spacing - wall_thickness * 3 - corner_wing_chamfer * sqrt(2),
                length * grid_spacing - wall_thickness * 3 - corner_wing_chamfer * sqrt(2)
            ],
            segments=top_clips
                ? [
                    [height - (grid_spacing - snap_body_width) / 2 - _top_clip_depth - _top_clip_height, 0],
                    [_top_clip_depth, -45],
                    [_top_clip_height, 0],
                    [_top_clip_depth + wall_thickness, 45],
                    [1, 0]
                ] : [
                    [height - (grid_spacing - snap_body_width) / 2 - (top_chamfer ? wall_thickness : 0), 0],
                    [wall_thickness+1, 45]
                ],
            wall_thickness=wall_thickness,
            zchamfer=corner_wing_chamfer - wall_thickness,
            hollow=false,
            solid_floor=false
        );
    }
}

module bin_dividers(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    top_chamfer = false,
    top_clips = true,
    snap_thickness = 8,
    outer_chamfer = 0,
    dividers_x = 0,
    dividers_y = 0,
    divider_height_percent = 80,
    snap_thickness = 8,
    divider_top_spacing = 0 // set by divider_height_mode
) {
    _divider_height = (height + snap_thickness - divider_top_spacing) * divider_height_percent / 100;

    _inner_width = width * grid_spacing - wall_thickness * 2;
    _inner_length = length * grid_spacing - wall_thickness * 2;

    intersection() {
        union() {
            bin_outer_volume(
                width=width,
                length=length,
                height=height,
                wall_thickness=wall_thickness,
                top_chamfer=top_chamfer,
                outer_chamfer=outer_chamfer,
                offset=-wall_thickness
            );

            right((width - 1) * grid_spacing / 2)
            back((length - 1) * grid_spacing / 2)
            for (row=[0:width-1], col=[0:length-1]) {
                left(row * grid_spacing)
                fwd(col * grid_spacing)
                down(snap_thickness)
                snap_inner_shell(
                    snap_thickness = snap_thickness,
                    hollow_snaps = false
                );
            }
        }
        
        up(_divider_height / 2 - snap_thickness)
        union() {
            for (i=[1:dividers_x]) {
                x = i * (width * grid_spacing) / (dividers_x + 1);
                right(x - width * grid_spacing / 2)
                cube(size=[wall_thickness, _inner_length, _divider_height], center=true);
            }
            for (j=[1:dividers_y]) {
                y = j * (length * grid_spacing) / (dividers_y + 1);
                back(y - length * grid_spacing / 2)
                cube(size=[_inner_width, wall_thickness, _divider_height], center=true);
            }
        }
    }
}

/**
    Bin walls and connectors to snap grid.

    * width (number, default 1): width of the bin in snap grid units
    * length (number, default 1): length of the bin in snap grid units
    * height (number, default 50): height of the bin in mm
    * wall_thickness (number, default 1): thickness of the bin walls in mm
    * outer_chamfer (number, default 0): size of the chamfer along the outer edges of the bin in mm
    * hollow_snaps (boolean, default true): if the snap connectors should be hollow or solid (if hollow, the connectors will be hollowed out with the same wall thickness as the bin walls; if solid, the connectors have a smooth top surface)
    * top_chamfer (boolean, default true): if the top edge of the bin should be chamfered 
    * top_clips (boolean, default true): allows other snaps to snap into the top of the bin
*/

module bin(
    width = 1, 
    length = 1, 
    height = 10, 
    wall_thickness = 1,
    outer_chamfer = 0,
    hollow_snaps = true,
    top_chamfer = true, 
    top_clips = true, 
    dividers = false,
    dividers_x = 0,
    dividers_y = 0,
    divider_height_percent = 80,
    snap_thickness = 8,
    divider_top_spacing = 0
) {
    bin_snap_connector(
        width=width,
        length=length,
        height=height,
        wall_thickness=wall_thickness,
        hollow_snaps=hollow_snaps,
        outer_chamfer=corner_wing_chamfer,
        top_chamfer=top_chamfer,
        top_clips=top_clips,
        snap_clip_top_offset=snap_clip_top_offset
    );

    if (dividers) {
        bin_dividers(
            width = width, // units of snap grid
            length = length, // units of snap grid
            height = height, // mm
            wall_thickness = wall_thickness, // mm
            snap_thickness = snap_thickness,
            top_chamfer = top_chamfer,
            top_clips = top_clips,
            outer_chamfer = corner_wing_chamfer,
            dividers_x = divider_sections_x - 1,
            dividers_y = divider_sections_y - 1,
            divider_height_percent = divider_height_percent,
            divider_top_spacing=divider_top_spacing,
        );
    }
}