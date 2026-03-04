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
include <BOSL2/std.scad>
include <./constants.scad>


module snap(directional=false, hollow_center=hollow_snaps, row=0, col=0, outer_snap_clips_only=false, wall_thickness=1) {
    bin_outer_chamfer = snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
    bin_inner_chamfer = snap_body_corner_chamfer - wall_thickness * 2 * sqrt(2);

    // TODO model directional clips and opposite-side clips
    _snap_clip_edges = outer_snap_clips_only
        ? concat(
            // row == 0 ? (directional ? [FRONT] : []) : [],
            row == 0 ? [FRONT] : [],
            col == 0 ? [LEFT] : [],
            // row == length - 1 ? (directional ? [BACK] : []) : [],
            row == length - 1 ? [BACK] : [],
            col == width - 1 ? [RIGHT] : []
        )
        : (directional ? snap_clip_edges_directional : snap_clip_edges_normal);

    down(snap_thickness / 2)

    // base
    diff()
    cuboid([snap_body_width, snap_body_width, snap_thickness], chamfer=snap_body_corner_chamfer, edges="Z") { 
        // clip
        attach(_snap_clip_edges, BOTTOM)
        back(snap_clip_vertical_offset)
        prismoid(size1=[snap_clip_width, snap_clip_thickness],
            size2=[undef, undef],
            height=snap_clip_depth,
            xang=15,
            yang=35);

        // "wings" in the top corners
        attach(snap_clip_wings, BOTTOM, align=TOP)
        down(snap_body_corner_chamfer/sqrt(2)+$overlap)
        prismoid(size1=[snap_body_corner_chamfer*sqrt(2), snap_corner_edge_height],
            size2=[undef, undef],
            height=snap_corner_edge_height,
            xang=45,
            yang=[45, 90]);

        // vertical cuts
        down(back_cut_offset_to_top)
        attach(_snap_clip_edges, FRONT, align=TOP, inside=true, shiftout=-back_cut_offset_to_edge)
        cuboid([back_cut_length, back_cut_thickness, snap_thickness], rounding=back_cut_thickness/2, edges=["Z", TOP+BACK]);

        // horizontal cuts
        down(side_cut_offset_to_top)
        attach(_snap_clip_edges, BOTTOM, align=TOP, inside=true)
        cuboid([back_cut_length, back_cut_thickness, back_cut_offset_to_edge+back_cut_thickness], rounding=back_cut_thickness/2, edges=["Z", TOP+BACK]);

        // small bottom chamfer
        // - edges
        edge_mask(BOTTOM)
        chamfer_edge_mask(chamfer=snap_bottom_edge_chamfer);
        zrot(45)
        // - corners
        edge_mask(BOTTOM)
        left(snap_body_width / 2 / sqrt(2) - snap_body_corner_chamfer * sqrt(2) - snap_bottom_edge_chamfer) // bosl, why left
        chamfer_edge_mask(chamfer=snap_bottom_edge_chamfer);

        // hollowed centers
        if (hollow_center) {
            attach(BOTTOM, BOTTOM, inside=true)
            up(wall_thickness)
            cuboid(
                [
                    snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * 2, 
                    snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * 2, 
                    snap_thickness - wall_thickness - snap_corner_edge_height + wall_thickness / sqrt(2)
                ],
                chamfer=(bin_inner_chamfer), 
                edges="Z"
            )

            attach(TOP, BOTTOM, inside=true)
            tag("remove")
            down(wall_thickness * sqrt(2))
            prismoid(
                size1=[snap_body_width - back_cut_offset_to_edge * 2, snap_body_width - back_cut_offset_to_edge * 2],
                size2=[undef, undef],
                xang=45,
                yang=45,
                height=snap_corner_edge_height+1,
                chamfer=(bin_inner_chamfer),
            );
        }
    }
}

module snap_grid() {
    grid_copies(spacing=snap_grid_spacing, n=[width, length])
    snap(directional=snap_directional_top_row && $row == 0, row=$row, col=$col);
}
