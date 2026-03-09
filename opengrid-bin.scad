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

include <./lib/constants.scad>
include <./modules/snap.scad>
include <./modules/bin.scad>


/* [Size settings] */
// Width, in grid tiles, of the bin.
width = 2; //[1:0.5:20]

// Length, in grid tiles, of the bin.
length = 2; //[1:0.5:20]

// Height, in mm, of the bin. Does not include the height of the base snap.
height = 100; //[5:5:300]

/* [Snap Body Settings] */

// Inner body of snaps will be mostly hollow, which extends the usable area of bins a little bit.
hollow_snaps = true;

// Use "Half-standard" if you plan on attaching to both sides of a full-size grid.
snap_thickness = 6.8; //[6.8:Standard - 6.8mm, 4:Lite - 4mm, 3.4:Half-standard - 3.4mm]

// "Fill" will extend the clip to be the same size as a directional tab when the snap thickness is set to to standard.
snap_clip_thickness_fill = false;

// If the top row has directional snaps, the bin will have to be inserted at an angle. However, the hold will be much stronger, and it can be e.g. wall-mounted if you wanted to.
snap_directional_top_row = true;

// Only keep the clips along the outside edge. Makes larger bins easier to insert/remove.  Auto sets it to true for full-size snaps and false for thinner snaps.
outer_snap_clips_only = "auto";//["auto", true, false]

// Double the wall thickness of the snap clips, which will make them harder to remove.
strong_clips = false;

/* [Bin settings] */
// Adds a small chamfer to the top of the bin, which allows them to stack easier and looks a bit nicer.
top_chamfer = true;

// Adds an inner ridge at the top of the bin walls to allow bins to snap into each other or add lids.
top_clips = true;

/* [Print settings] */
// Wall thickness. Should be a multiple of your printer's line width.
wall_thickness = 1;


// Offset most walls by this many mm. Adjust to get a good fit.
$slop = -0.05;


/* [Preview Settings] */
fast_preview = true; // Lower-resolution previews

/* [Hidden] */

back_cut_offset_to_edge = strong_clips ? 1.4 : 1;
snap_clip_thickness = snap_clip_thickness_fill
    ? (max(snap_thickness - 2.8, 2))
    : (snap_thickness == 6.8 ? 2 : 1.8); // TODO check if this difference is necessary

// snap clip offset starts at center of snap wall and always starts 1.4mm from top
snap_clip_vertical_offset = snap_clip_thickness_fill == "fill"
    ? 0
    : (snap_thickness - snap_clip_thickness) / 2 - snap_clip_top_offset;
    
bin_outer_chamfer = snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
bin_inner_chamfer = snap_body_corner_chamfer - wall_thickness * 2 * sqrt(2);

use_outer_snap_clips_only = outer_snap_clips_only == "auto" ? (snap_thickness == 6.8) : outer_snap_clips_only;

module bin_shell() {
    // $overlap = 0.01;
    // up((snap_grid_spacing - snap_body_width) / 2)
    // diff()

    // // base to connect snaps to full size of bin walls
    // cuboid([width * snap_grid_spacing, length * snap_grid_spacing, wall_thickness], chamfer=bin_outer_chamfer, edges="Z", anchor=BOTTOM) {
    //     attach(BOTTOM, TOP)
    //     grid_copies(spacing=snap_grid_spacing, n=[width, length])
    //     // Connect the top of each snap to the bin base using 45 degree chamfers, to make sure it prints well and leaves a bit of
    //     // clearance above the grid since overhangs can droop slightly.
    //     prismoid(
    //         size1=[snap_body_width, snap_body_width],
    //         size2=[snap_grid_spacing, snap_grid_spacing],
    //         height=(snap_grid_spacing - snap_body_width) / 2,
    //         chamfer=bin_outer_chamfer,
    //     );

    //     if (hollow_snaps) {
    //         attach(TOP, TOP, inside=true)
    //         grid_copies(spacing=snap_grid_spacing, n=[width, length])
    //         // snap->bin connection chamfer inner cut
    //         prismoid(
    //             size1=[snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2), snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2)],
    //             size2=[snap_grid_spacing - wall_thickness * sqrt(2) / 2, snap_grid_spacing - wall_thickness * sqrt(2) / 2],
    //             height=(snap_grid_spacing - wall_thickness * sqrt(2) / 2 - (snap_body_width - back_cut_offset_to_edge * 2 - back_cut_thickness * 2 - wall_thickness * sqrt(2))) / 2,
    //             chamfer=bin_inner_chamfer,
    //         );
    //     }
    // }

    // // bin walls
    // up((snap_grid_spacing - snap_body_width) / 2)
    // diff()
    //     cuboid(
    //         [
    //             width * snap_grid_spacing,
    //             length * snap_grid_spacing,
    //             height - (snap_grid_spacing - snap_body_width) / 2 + (top_chamfer ? wall_thickness : 0)
    //         ], 
    //         chamfer=bin_outer_chamfer,
    //         edges="Z",
    //         anchor=BOTTOM
    //     )
    //     attach(TOP, TOP, inside=true)
    //     // main inner cut
    //     cuboid(
    //         [
    //             width * snap_grid_spacing - wall_thickness * 2,
    //             length * snap_grid_spacing - wall_thickness * 2,
    //             height - (snap_grid_spacing - snap_body_width) / 2 + 0.02 + (top_chamfer ? wall_thickness : 0)
    //         ], 
    //         chamfer=bin_inner_chamfer, 
    //         edges="Z",
    //     )
    //     if (top_chamfer) {
    //         attach(TOP, TOP, inside=true)
    //         // top chamfer cut
    //         prismoid(
    //             size1=[
    //                 width * snap_grid_spacing - wall_thickness * 2,
    //                 length * snap_grid_spacing - wall_thickness * 2
    //             ], 
    //             size2=[
    //                 width * snap_grid_spacing,
    //                 length * snap_grid_spacing
    //             ], 
    //             height=wall_thickness + .01,
    //             chamfer1=bin_inner_chamfer,
    //             chamfer2=bin_outer_chamfer, 
    //         );
    //     }

    // if (top_clips) {
    //     // how far the top notch sticks out:
    //     _clip_depth = (snap_grid_spacing - wall_thickness * 2) / 2 - snap_body_width / 2;
    //     // height is the inset into the top of the bin, plus the extra chamfer along the bottom that doesn't interact with the snap clip:
    //     _clip_height = snap_clip_top_offset + _clip_depth + wall_thickness;

    //     up(height - _clip_height / 2)
    //     diff()
    //     cuboid(
    //         [width * snap_grid_spacing - wall_thickness * 2, length * snap_grid_spacing - wall_thickness * 2, _clip_height],
    //         chamfer=bin_inner_chamfer,
    //         edges="Z"
    //     )
    //     attach(CENTER, BOTTOM, inside=true)
    //     zflip_copy()
    //     down(_clip_height / 2 + 0.02)
    //     prismoid(
    //         size2=[width * snap_grid_spacing - wall_thickness * 2 - _clip_height, length * snap_grid_spacing - wall_thickness * 2 - _clip_height],
    //         size1=[undef, undef],
    //         xang=45,
    //         yang=45,
    //         height=_clip_height / 2 + 0.02,
    //         chamfer=bin_inner_chamfer
    //     )
    //     attach(CENTER, CENTER, inside=true)
    //     cuboid(
    //         [
    //             snap_body_width + snap_grid_spacing * (width - 1),
    //             snap_body_width + snap_grid_spacing * (length - 1),
    //             snap_clip_top_offset * 2
    //         ],
    //         chamfer=bin_inner_chamfer,
    //         edges="Z"
    //     )
    //     ;
    // }
}

// up(snap_thickness/2)
// back_half(y=0, convexity=50)
// bin_shell();
render()
left(snap_grid_spacing / 2+ 1)
back_half() {
    bin(
        width=width,
        length=length,
        height=height,
        wall_thickness=wall_thickness,
        hollow_snaps=hollow_snaps,
        outer_chamfer=bin_outer_chamfer
    );
    snap_grid(outer_snap_clips_only=use_outer_snap_clips_only);
}

render()
right(snap_grid_spacing / 2 + 1)
back_half() {
    $overlap = 1;
    bin(
        width=width,
        length=length,
        height=height,
        wall_thickness=wall_thickness,
        hollow_snaps=hollow_snaps,
        outer_chamfer=bin_outer_chamfer
    );
    snap_grid(outer_snap_clips_only=use_outer_snap_clips_only);
}
