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
include <./snap.scad>


/* [Size settings] */
// Width, in grid tiles, of the bin.
width = 2; //[1:0.5:20]

// Length, in grid tiles, of the bin.
length = 2; //[1:0.5:20]

// Height, in mm, of the bin. Does not include the height of the base snap.
height = 10; //[5:5:300]

/* [Snap Body Settings] */

// Inner body of snaps will be mostly hollow, which extends the usable area of bins a little bit.
hollow_snaps = true;

// Use "Half-standard" if you plan on attaching to both sides of a full-size grid.
snap_thickness = 6.8; //[6.8:Standard - 6.8mm, 4:Lite - 4mm, 3.4:Half-standard - 3.4mm]

// "Fill" will extend the clip to be the same size as a directional tab when the snap thickness is set to to standard.
snap_clip_thickness_fill = false;

// If the top row has directional snaps, the bin will have to be inserted at an angle. However, the hold will be much stronger, and it can be e.g. wall-mounted if you wanted to.
snap_directional_top_row = true;

// Only keep the clips along the outside edge. Recommended, especially with larger bins.
outer_snap_clips_only = true;

// Double the wall thickness of the snap clips, which will make them harder to remove.
strong_clips = false;

/* [Print settings] */
// Wall thickness. Should be a multiple of your printer's line width.
wall_thickness = 1;


// Offset most walls by this many mm. Adjust to get a good fit.
$slop = -0.05;


/* [Preview Settings] */
fast_preview = true; // Lower-resolution previews

/* [Hidden] */

// measurements
snap_body_width = 24.8;

snap_grid_spacing = 28;

directional_arrow_depth = 0.2;
directional_slant_depth_standard = 0.8;
directional_slant_depth_lite = 0.2;


basic_nub_width = 10.8;
basic_nub_height_standard = 2; //0.1
basic_nub_height_lite = 1.8;
basic_nub_depth = 0.4;
basic_nub_top_width = 6.8;
basic_nub_top_angle = 35;
basic_nub_bottom_angle = 35;
basic_nub_fillet_radius = 15;


back_cut_length = 12.4;
back_cut_thickness = 0.6;
back_cut_offset_to_top = 0.6;
back_cut_offset_to_edge = strong_clips ? 1.4 : 0.7;

side_cut_thickness = 0.4; //0.1
side_cut_depth = 0.8; //0.1
side_cut_offset_to_top = 0.8; //0.1

snap_body_corner_outer_diagonal = 2.7 + 1 / sqrt(2);
snap_body_corner_chamfer = snap_body_corner_outer_diagonal * sqrt(2);
snap_body_corner_inner_diagonal = snap_body_width * sqrt(2) / 2 - snap_body_corner_outer_diagonal;
snap_corner_edge_height = 1.5;
snap_body_top_corner_extrude = 1.2;

snap_clip_width = 10.8;
snap_clip_depth = 0.4;
snap_clip_thickness = snap_clip_thickness_fill
    ? (max(snap_thickness - 2.8, 2))
    : (snap_thickness == 6.8 ? 2 : 1.8); // TODO check if this difference is necessary

snap_clip_edges_normal = [LEFT, FRONT, RIGHT, BACK];
snap_clip_edges_directional = [LEFT, FRONT, RIGHT];
snap_clip_wings = [LEFT+FRONT, RIGHT+FRONT, LEFT+BACK, RIGHT+BACK];

// distance from top of snap to top of clip
snap_clip_top_offset = 1.4;

bin_outer_chamfer = snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
bin_inner_chamfer = snap_body_corner_chamfer - wall_thickness * 2 * sqrt(2);

// snap clip offset starts at center of snap wall and always starts 1.4mm from top
snap_clip_vertical_offset = snap_clip_thickness_fill == "fill"
    ? 0
    : (snap_thickness - snap_clip_thickness) / 2 - snap_clip_top_offset;

module snap(directional=false, hollow_center=hollow_snaps, row=0, col=0) {
    echo(parent_module=parent_module(0));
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

    echo(str("Snap at row ", row, " col ", col, " with clip edges: ", _snap_clip_edges));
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
        edge_mask(BOTTOM)
        chamfer_edge_mask(chamfer=0.4);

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

module bin_shell() {
    // base to connect snaps to full size of bin walls
    _extra_inset = 1;

    diff()
    up((snap_grid_spacing - snap_body_width) / 2 + wall_thickness - _extra_inset)
    cuboid([width * snap_grid_spacing, length * snap_grid_spacing, wall_thickness], chamfer=bin_outer_chamfer, edges="Z", anchor=BOTTOM) {
        attach(BOTTOM, TOP)
        grid_copies(spacing=snap_grid_spacing, n=[width, length])
        prismoid(
            size1=[snap_body_width - wall_thickness * 2 - _extra_inset * 2, snap_body_width - wall_thickness * 2 - _extra_inset * 2],
            size2=[snap_grid_spacing, snap_grid_spacing],
            height=(snap_grid_spacing - snap_body_width) / 2 + wall_thickness + _extra_inset,
            chamfer=bin_outer_chamfer,
        );

        if (hollow_snaps) {
            attach(TOP, TOP, inside=true)
            grid_copies(spacing=snap_grid_spacing, n=[width, length])
            prismoid(
                size1=[snap_body_width - wall_thickness * 6 - _extra_inset * 2, snap_body_width - wall_thickness * 6 - _extra_inset * 2],
                size2=[snap_grid_spacing - wall_thickness * 2, snap_grid_spacing - wall_thickness * 2],
                height=(snap_grid_spacing - snap_body_width) / 2 + wall_thickness * 2 + _extra_inset + .02,
                chamfer=bin_inner_chamfer,
            )
            attach(TOP, TOP, inside=true)
            cuboid(
                [
                    snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * 2, 
                    snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * 2, 
                    snap_thickness - wall_thickness - snap_corner_edge_height + wall_thickness / sqrt(2)
                ],
                chamfer=(bin_inner_chamfer), 
                edges="Z"
            );
        }
        attach(TOP, BOTTOM)
        cuboid(
            [
                width * snap_grid_spacing,
                length * snap_grid_spacing,
                height - (snap_grid_spacing - snap_body_width) / 2
            ], 
            chamfer=bin_outer_chamfer,
            edges="Z",
        )
        attach(TOP, TOP, inside=true)
        cuboid(
            [
                width * snap_grid_spacing - wall_thickness * 2,
                length * snap_grid_spacing - wall_thickness * 2,
                height - (snap_grid_spacing - snap_body_width) / 2 + .01
            ], 
            chamfer=bin_inner_chamfer, 
            edges="Z",
        )
        attach(TOP, TOP, inside=true)
        prismoid(
            size1=[
                width * snap_grid_spacing - wall_thickness * 2,
                length * snap_grid_spacing - wall_thickness * 2
            ], 
            size2=[
                width * snap_grid_spacing,
                length * snap_grid_spacing
            ], 
            height=wall_thickness + .01,
            chamfer1=bin_inner_chamfer,
            chamfer2=bin_outer_chamfer, 
        );
    }

}

// back_half(y=0, convexity=50)
snap_grid();

// up(snap_thickness/2)
back_half(y=0)
bin_shell();