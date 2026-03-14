LEFT = 90;
BACK = 180;
RIGHT = 270;
FRONT = 0;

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
back_cut_thickness = 1;
back_cut_offset_to_top = 0.6;

side_cut_thickness = 0.4; //0.1
side_cut_depth = 0.8; //0.1
side_cut_offset_to_top = 0.8; //0.1

snap_body_corner_outer_diagonal = 2.7 + 1 / sqrt(2);
snap_body_corner_chamfer = snap_body_corner_outer_diagonal * sqrt(2);
snap_body_corner_inner_diagonal = snap_body_width * sqrt(2) / 2 - snap_body_corner_outer_diagonal;
snap_corner_edge_height = 1.5;
snap_body_top_corner_extrude = 1.2;
snap_bottom_edge_chamfer = 0.2;

snap_clip_width = 10.8;
snap_clip_depth = 0.4;

grid_clip_height = 1.8;

snap_clip_edges_normal = [LEFT, FRONT, RIGHT, BACK];
snap_clip_edges_directional = [LEFT, FRONT, RIGHT];
snap_clip_wings = [LEFT+FRONT, RIGHT+FRONT, LEFT+BACK, RIGHT+BACK];

// distance from top of snap to top of clip
snap_clip_top_offset = 1.4;

// 12 light rainbow debug colors
_debug_colors = [
    "#00FFFF",
    "#4264ff",
    "#ff43ff",
    "#ff9e42",
    "#b2ff42",
    "#42c6ff",
    "#b264ff",
    "#ff5656",
    "#ffe242",
    "#42ff9e",
];