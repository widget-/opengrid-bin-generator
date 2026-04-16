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

module snap_outer_shell(
    snap_thickness = 6.8,
    wall_thickness = 1,
    hollow_snaps = true
) {
    prism_stack(
        base=[snap_body_width, snap_body_width],
        segments=[
            [snap_thickness - corner_wing_thickness - corner_wing_outer_thickness, 0],
            [corner_wing_thickness, 0, [undef, corner_wing_chamfer]],
            [corner_wing_outer_thickness, 0]
        ],
        wall_thickness=back_cut_offset_to_edge,
        zchamfer=snap_body_chamfer_width,
        base_chamfer=snap_bottom_edge_chamfer,
        top_chamfer=0,
        hollow=hollow_snaps,
        solid_floor=false
    );
}

module snap(
    directional=false,
    hollow_snaps=false,
    row=0,
    col=0,
    wall_thickness=1,
    snap_thickness=8,
    snap_clip_thickness=grid_clip_height,
    back_cut_offset_to_edge=back_cut_offset_to_edge,
    clips_enabled=true
) {
    down(snap_thickness) {
        difference() {
            union() {
                // main outer shell
                snap_outer_shell(snap_thickness=snap_thickness, wall_thickness=wall_thickness, hollow_snaps=hollow_snaps);

                if (clips_enabled) {
                    zrot_copies(angles=[0, 90, 180, 270]) {
                        // _edge_clip_angled_segment_length = edge_clip_depth / sin(edge_clip_vertical_chamfer_angle);
                        _edge_clip_angled_segment_length = .6; // TODO
                        // clip notches
                        fwd(snap_body_width / 2 - .1)
                        up(snap_thickness - edge_clip_height - snap_clip_top_offset)
                        prism_stack(
                            base=[edge_clip_width, 0.2],
                            segments=[
                                [_edge_clip_angled_segment_length , edge_clip_vertical_chamfer_angle],
                                [edge_clip_height - _edge_clip_angled_segment_length * 2, 0],
                                [_edge_clip_angled_segment_length, -edge_clip_vertical_chamfer_angle],
                            ],
                            zchamfer=0,
                            wall_thickness=0.05,
                            hollow=false
                        );
                    }
                }

                // since the clips require cutouts, there's an "inner" shell mostly just for hollow mode
                if (hollow_snaps) {
                    _hollow_base_width = snap_body_width - back_cut_offset_to_edge * 2 - back_cutout_thickness * 2;
                    _outer_shell_connection_point = (snap_thickness - edge_clip_distance_from_top);
                    // first segment is vertical, second connects the two shells at the top with a 45 degree outward angle
                    _first_segment = _outer_shell_connection_point - (snap_body_width - _hollow_base_width) / 2;
                    _second_segment = (snap_body_width - _hollow_base_width) / 2;
                    prism_stack(
                        base=[_hollow_base_width, _hollow_base_width],
                        segments=[
                            [_first_segment, 0],
                            [snap_thickness - _first_segment - _second_segment, 0],
                            [_second_segment, 45, [undef, corner_wing_chamfer]],
                        ],
                        wall_thickness=wall_thickness,
                        zchamfer=snap_body_chamfer_width - (snap_body_width - _hollow_base_width),
                        base_chamfer=snap_bottom_edge_chamfer,
                        top_chamfer=0,
                        hollow=hollow_snaps,
                        solid_floor=true
                    );

                }
            } // end union

            if (clips_enabled) {
                zrot_copies(angles=[0, 90, 180, 270]) {
                    // horizontal clip cutouts
                    fwd(snap_body_width / 2 + .1)
                    up(snap_thickness - cutout_distance_from_top - side_cutout_height / 2)
                    rotate([-90, 0, 0])
                    // zchamfered_cube(
                    //     size=[cutout_width, side_cutout_height, back_cut_offset_to_edge + .1],
                    //     chamfer=side_cutout_height/3
                    // );
                    prism_stack(
                        base=[cutout_width, side_cutout_height],
                        segments=[
                            [back_cut_offset_to_edge +  back_cutout_thickness / 2, 0],
                            [side_cutout_height / 2, -45],
                        ],
                        zchamfer=side_cutout_height/3,
                        hollow=false
                    );

                    // vertical clip cutouts
                    fwd(snap_body_width / 2 - back_cut_offset_to_edge -  back_cutout_thickness / 2)
                    up(-side_cutout_height / 2)
                    prism_stack(
                        base=[cutout_width, back_cutout_thickness],
                        segments=[
                            [snap_thickness - cutout_distance_from_top - side_cutout_height / 2, 0],
                            [back_cutout_thickness / 2, -45],
                        ],
                        zchamfer=back_cutout_thickness/3,
                        hollow=false
                    );
                }
            }
        }
    }
}

module snap_grid(
    width=1,
    length=1,
    snap_thickness=8,
    snap_clip_thickness=grid_clip_height,
    snap_clip_vertical_offset=0,
    directional_top_row=false,
    outer_snap_clips_only=false,
    wall_thickness=1
) {
    right((width - 1) * grid_spacing / 2);
    back((length - 1) * grid_spacing / 2);
    for (row=[0:width-1], col=[0:length-1]) {
        left(row * grid_spacing);
        fwd(col * grid_spacing);
        _perimeter = row == 0 || row == width - 1 || col == 0 || col == length - 1;
        snap(
            directional=directional_top_row && row == 0,
            hollow_snaps=hollow_snaps,
            row=row,
            col=col,
            clips_enabled=outer_snap_clips_only ? _perimeter : true,
            wall_thickness=wall_thickness,
            snap_thickness=snap_thickness,
            snap_clip_thickness=snap_clip_thickness,
            back_cut_offset_to_edge=back_cut_offset_to_edge
        );
    }
}
