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

module test_bin() {
    bin(
        // width=width,
        // length=length,
        // height=height,
        // wall_thickness=wall_thickness,
        // hollow_snaps=hollow_snaps,
        // outer_chamfer=bin_outer_chamfer
    );
    snap_grid();
}

// up(snap_thickness/2)
// back_half(y=0, convexity=50)
// bin_shell();
// render()
left(snap_grid_spacing / 2+ 1)
back_half() {
    test_bin();
}

// render()
right(snap_grid_spacing / 2 + 1)
back_half() {
    // overlap testing removed
    test_bin();
}
