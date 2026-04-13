include <./lib/constants.scad>
include <./modules/snap.scad>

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
    
bin_outer_chamfer = snap_body_chamfer_width;//snap_body_corner_chamfer - snap_corner_edge_height * sqrt(2);
bin_inner_chamfer = snap_body_chamfer_width - wall_thickness * 2 * sqrt(2);

$overlap = .02;

// render()
// back_half()
snap(
    directional=snap_directional_top_row,
    hollow_snaps=hollow_snaps,
    outer_snap_clips_only=outer_snap_clips_only == "auto" ? (snap_thickness == 6.8) : outer_snap_clips_only,
    wall_thickness=wall_thickness,
    snap_thickness=snap_thickness,
    snap_clip_thickness=snap_clip_thickness,
    back_cut_offset_to_edge=back_cut_offset_to_edge
);