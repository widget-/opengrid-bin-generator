
include <../lib/shapes.scad>
include <../lib/distributors.scad>
include <../lib/transforms.scad>

include <../lib/constants.scad>

module bin_snap_connector(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    hollow_snaps = true, // if the snaps are hollow the connector should be too
    outer_chamfer = 0, // mm
) {
    // Effectively we want at least a little bit of clearance above the grid
    // since we have to bridge a bit. The connectors will go up one wall_thickness
    // and then bridge from that point.
    difference() {
        union() {
            // The height might end up more than the space to fill, so check what our segments should look like
            // _main_segments = (wall_thickness * 2 > bin_outer_chamfer * sqrt(2)) ? [
            // ] : [
            //     [wall_thickness * 2, 45],
            //     [(snap_grid_spacing - snap_body_width) / 2 - wall_thickness * 2, 45]
            // ];
            right((width - 1) * snap_grid_spacing / 2)
            back((length - 1) * snap_grid_spacing / 2)
            for (row=[0:width-1], col=[0:length-1]) {
                left(row * snap_grid_spacing)
                fwd(col * snap_grid_spacing)
                prism_stack(
                    base=[snap_body_width, snap_body_width],
                    segments=[
                        [(snap_grid_spacing - snap_body_width) / 2, 45],
                        [height - (snap_grid_spacing - snap_body_width) / 2 + (top_chamfer ? wall_thickness : 0), 0]
                    ],
                    wall_thickness=wall_thickness,
                    zchamfer=outer_chamfer,
                    hollow=false,
                    solid_floor=false
                );
            }

            up(wall_thickness)
            prism_stack(
                base=[
                    width * snap_grid_spacing - wall_thickness * 2 - bin_outer_chamfer * sqrt(2),
                    length * snap_grid_spacing - wall_thickness * 2 - bin_outer_chamfer * sqrt(2)
                ],
                segments=[
                    [wall_thickness, 45],
                    [height - wall_thickness * 2 + (top_chamfer ? wall_thickness : 0), 0]
                ],
                wall_thickness=wall_thickness,
                zchamfer=outer_chamfer,
                hollow=false,
                solid_floor=false
            );
        }
        // main inner cut
        right((width - 1) * snap_grid_spacing / 2)
        back((length - 1) * snap_grid_spacing / 2)
        for (row=[0:width-1], col=[0:length-1]) {
            // how far the top notch sticks out:
            _top_clip_depth = (snap_grid_spacing - wall_thickness * 2) / 2 - snap_body_width / 2;
            // height is the inset into the top of the bin, plus the extra chamfer along the bottom that doesn't interact with the snap clip:
            _top_clip_height = snap_clip_top_offset - _top_clip_depth + wall_thickness;

            left(row * snap_grid_spacing)
            fwd(col * snap_grid_spacing)
            up((hollow_snaps ? 0 : (snap_grid_spacing - snap_body_width) / 2))
            prism_stack(
                base=[
                    (hollow_snaps ? snap_body_width : snap_grid_spacing) - wall_thickness * 2,
                    (hollow_snaps ? snap_body_width : snap_grid_spacing) - wall_thickness * 2
                ],
                segments=hollow_snaps
                ? (top_clips
                    ? [
                        [(snap_grid_spacing - snap_body_width) / 2, 45],
                        [height - (snap_grid_spacing - snap_body_width) / 2 - _top_clip_depth - _top_clip_height, 0],
                        [_top_clip_depth, -45],
                        [_top_clip_height, 0],
                        [_top_clip_depth + wall_thickness, 45],
                        [1, 0]
                    ] : [
                        [(snap_grid_spacing - snap_body_width) / 2, 45],
                        [height - (snap_grid_spacing - snap_body_width) / 2 + 1, 0]
                    ]
                ) : (top_clips
                    ? [
                        [height, 0]
                    ] : [
                        [height, 0]
                    ]
                ),
                wall_thickness=wall_thickness,
                zchamfer=bin_inner_chamfer,
                hollow=false,
                solid_floor=false,
                extra_bottom=$overlap
            );
        }
        up(wall_thickness * 2)
        prism_stack(
            base=[
                width * snap_grid_spacing - wall_thickness * 3 - bin_inner_chamfer * sqrt(2),
                length * snap_grid_spacing - wall_thickness * 3 - bin_inner_chamfer * sqrt(2)
            ],
            segments=[
                [height - wall_thickness * 2.5 /* ?? */ + (top_chamfer ? wall_thickness : 0), 0],
                [wall_thickness+1, 45]
            ],
            wall_thickness=wall_thickness,
            zchamfer=bin_inner_chamfer,
            hollow=false,
            solid_floor=false
        );
    }
}

module bin_walls(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    top_chamfer = false,
    top_clips = false
) {
    // up((snap_grid_spacing - snap_body_width) / 2)
    // difference() {
    //     union() {
    //         // snap->bin connectors
    //         right((width - 1) * snap_grid_spacing / 2)
    //         back((length - 1) * snap_grid_spacing / 2)
    //         for (row=[0:width-1], col=[0:length-1]) {
    //             left(row * snap_grid_spacing)
    //             fwd(col * snap_grid_spacing)
    //             prism_stack(
    //                 base=[snap_grid_spacing, snap_grid_spacing],
    //                 segments=[
    //                     [height, 0]
    //                 ],
    //                 zchamfer=bin_outer_chamfer,
    //             );
    //         }
    //     }
    // }
}


module bin(
    width = 1, // units of snap grid
    length = 1, // units of snap grid
    height = 50, // mm
    wall_thickness = 1, // mm
    outer_chamfer = 0, // mm
    hollow_snaps = true, // if the snaps are hollow the connector should be too
    top_chamfer = false, // if the top edge of the bin should be chamfered (will make it easier to insert into tight spaces)
) {
    bin_snap_connector(
        width=width,
        length=length,
        height=height,
        wall_thickness=wall_thickness,
        hollow_snaps=hollow_snaps,
        outer_chamfer=bin_outer_chamfer
    );

    bin_walls(
        width=width,
        length=length,
        height=height,
        wall_thickness=wall_thickness,
        top_chamfer=top_chamfer,
        top_clips=true
    );
}