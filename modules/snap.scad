/* 
Licensed Creative Commons Attribution 4.0 International

---

This openSCAD file requires the BOSL2 library. Get it at https://github.com/BelfrySCAD/BOSL2/wiki#installation

---

Based on measurements from opengrid_parametric_snap.scad by mitufy. https://github.com/mitufy/opengrid-projects

mitufy's work is inspired by BlackjackDuck's work here: https://github.com/AndyLevesque/QuackWorks
and Jan's work here: https://github.com/jp-embedded/opengrid

The openGrid system is created by David D. https://www.printables.com/model/1214361-opengrid-walldesk-mounting-framework-and-ecosystem
*/
include <../lib/shapes.scad>
include <../lib/distributors.scad>
include <../lib/transforms.scad>

include <../lib/constants.scad>

// no-bosl version of snap
module snap(directional=false, hollow_snaps=false, row=0, col=0, outer_snap_clips_only=false, wall_thickness=1, snap_thickness=8, snap_clip_thickness=grid_clip_height, back_cut_offset_to_edge=side_cut_depth) {
    bin_outer_chamfer = snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
    bin_inner_chamfer = snap_body_corner_chamfer - wall_thickness * 2 * sqrt(2);


    down(snap_thickness) {
        difference() {
            union() {
                // main outer shell
                prism_stack(
                    base=[snap_body_width, snap_body_width],
                    segments=[
                        [snap_thickness, 0]
                    ],
                    wall_thickness=wall_thickness,
                    zchamfer=snap_body_corner_chamfer,
                    base_chamfer=snap_bottom_edge_chamfer,
                    top_chamfer=0,
                    hollow=hollow_snaps,
                    solid_floor=false
                );

                zrot_copies(angles=[0, 90, 180, 270]) {
                    // clip notches
                    fwd(snap_body_width / 2 - .05)
                    up(snap_thickness - snap_clip_thickness - snap_clip_top_offset)
                    prism_stack(
                        base=[snap_clip_width, 0.1, snap_clip_thickness],
                        segments=[
                            [snap_clip_thickness / 3, asin(snap_clip_depth / snap_clip_thickness * 3)],
                            [snap_clip_thickness / 3, 0],
                            [snap_clip_thickness / 3, -asin(snap_clip_depth / snap_clip_thickness * 3)],
                        ],
                        zchamfer=0,
                        wall_thickness=0.05,
                        hollow=false
                    );
                }

                // since the clips require cutouts, there's an "inner" shell mostly just for hollow mode
                if (hollow_snaps) {
                    prism_stack(
                        base=[
                            snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2,
                            snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2
                        ],
                        segments=[
                            [snap_thickness - back_cut_offset_to_edge - back_cut_thickness, 0],
                            [back_cut_offset_to_edge + back_cut_thickness, 45]
                        ],
                        wall_thickness=wall_thickness,
                        zchamfer=bin_outer_chamfer,
                        base_chamfer=wall_thickness * 2,
                        top_chamfer=0,
                        hollow=hollow_snaps,
                        solid_floor=true
                    );
                    // connect the corners on the bottom
                    prism_stack(
                        base=[
                            snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 , 
                            snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 
                        ],
                        segments=[
                            [wall_thickness * 2, 0]
                        ],
                        zchamfer=wall_thickness,
                        base_chamfer=wall_thickness / 2,
                        hollow=true,
                        solid_floor=true
                    );
                }
            } // end union

            // clear out the awkward point where the two chamfer sizes interact
            if (hollow_snaps) {
                up(snap_thickness - back_cut_offset_to_edge - back_cut_thickness)
                prism_stack(
                    base=[
                        snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2,
                        snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2
                    ],
                    segments=[
                        [back_cut_offset_to_edge + back_cut_thickness, 45]
                    ],
                    wall_thickness=wall_thickness,
                    zchamfer=bin_inner_chamfer,
                    base_chamfer=wall_thickness,
                    top_chamfer=0,
                    hollow=false,
                    solid_floor=false
                );
            }

            zrot_copies(angles=[0, 90, 180, 270]) {
                // horizontal clip cutouts
                fwd(snap_body_width / 2 - back_cut_offset_to_edge / 2 + back_cut_thickness / 2)
                up(snap_thickness - back_cut_offset_to_top - back_cut_thickness / 2)
                rotate([90, 0, 0])
                zchamfered_cube(size=[back_cut_length, side_cut_thickness, back_cut_offset_to_edge+back_cut_thickness], chamfer=side_cut_thickness/3);
            }
        }
    }
}

module snap_grid(width=1, length=1, outer_snap_clips_only=false, directional=false) {
    right((width - 1) * snap_grid_spacing / 2)
    back((length - 1) * snap_grid_spacing / 2)
    for (row=[0:width-1], col=[0:length-1]) {
        left(row * snap_grid_spacing)
        fwd(col * snap_grid_spacing)
        snap(directional=snap_directional_top_row && row == 0, row=row, col=col, outer_snap_clips_only=outer_snap_clips_only);
    }
}
