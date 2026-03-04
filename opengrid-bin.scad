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
include <./lib/constants.scad>
include <./lib/snap.scad>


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

back_cut_offset_to_edge = strong_clips ? 1.4 : 0.7;
snap_clip_thickness = snap_clip_thickness_fill
    ? (max(snap_thickness - 2.8, 2))
    : (snap_thickness == 6.8 ? 2 : 1.8); // TODO check if this difference is necessary

// snap clip offset starts at center of snap wall and always starts 1.4mm from top
snap_clip_vertical_offset = snap_clip_thickness_fill == "fill"
    ? 0
    : (snap_thickness - snap_clip_thickness) / 2 - snap_clip_top_offset;
    
bin_outer_chamfer = snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
bin_inner_chamfer = snap_body_corner_chamfer - wall_thickness * 2 * sqrt(2);

module bin_shell() {
    $overlap = 0.02; // pls render well
    diff()
    up((snap_grid_spacing - snap_body_width) / 2)

    // base to connect snaps to full size of bin walls
    cuboid([width * snap_grid_spacing, length * snap_grid_spacing, wall_thickness], chamfer=bin_outer_chamfer, edges="Z", anchor=BOTTOM) {
        attach(BOTTOM, TOP)
        grid_copies(spacing=snap_grid_spacing, n=[width, length])
        // Connect the top of each snap to the bin base using 45 degree chamfers, to make sure it prints well and leaves a bit of
        // clearance above the grid since overhangs can droop slightly.
        prismoid(
            size1=[snap_body_width, snap_body_width],
            size2=[snap_grid_spacing, snap_grid_spacing],
            height=(snap_grid_spacing - snap_body_width) / 2,
            chamfer=bin_outer_chamfer,
        );

        if (hollow_snaps) {
            attach(TOP, TOP, inside=true)
            grid_copies(spacing=snap_grid_spacing, n=[width, length])
            // snap->bin connection chamfer inner cut
            prismoid(
                size1=[snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2), snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2)],
                size2=[snap_grid_spacing - wall_thickness * sqrt(2) / 2, snap_grid_spacing - wall_thickness * sqrt(2) / 2],
                height=(snap_grid_spacing - wall_thickness * sqrt(2) / 2 - (snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2))) / 2,
                chamfer=bin_inner_chamfer,
            );
        }


        // attach(TOP, BOTTOM, overlap=wall_thickness)
        // cuboid(
        //     [
        //         width * snap_grid_spacing,
        //         length * snap_grid_spacing,
        //         height - (snap_grid_spacing - snap_body_width) / 2
        //     ], 
        //     chamfer=bin_outer_chamfer,
        //     edges="Z",
        // )
        // attach(TOP, TOP, inside=true)
        // cuboid(
        //     [
        //         width * snap_grid_spacing - wall_thickness * 2,
        //         length * snap_grid_spacing - wall_thickness * 2,
        //         height - (snap_grid_spacing - snap_body_width) / 2 + .01
        //     ], 
        //     chamfer=bin_inner_chamfer, 
        //     edges="Z",
        // )
        // attach(TOP, TOP, inside=true)
        // prismoid(
        //     size1=[
        //         width * snap_grid_spacing - wall_thickness * 2,
        //         length * snap_grid_spacing - wall_thickness * 2
        //     ], 
        //     size2=[
        //         width * snap_grid_spacing,
        //         length * snap_grid_spacing
        //     ], 
        //     height=wall_thickness + .01,
        //     chamfer1=bin_inner_chamfer,
        //     chamfer2=bin_outer_chamfer, 
        // )
        ;
    }

}

// back_half(y=0, convexity=50)
snap_grid();

// up(snap_thickness/2)
back_half(y=0, convexity=50)
bin_shell();