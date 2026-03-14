include <./lib/shapes.scad>
include <./lib/transforms.scad>
include <./modules/snap.scad>
include <./modules/bin.scad>
include <./lib/constants.scad>


module test_stack(extra_debug = "") {
    echo("Test stack: ", extra_debug);
    snap(hollow_snaps=true);
    // prism_stack(
    //     base=[snap_body_width, snap_body_width],
    //     segments=[
    //         [8, 0]
    //     ],
    //     wall_thickness=1,
    //     zchamfer=snap_body_corner_chamfer,
    //     base_chamfer=1,
    //     top_chamfer=0,
    //     hollow=true,
    //     solid_floor=false
    // );
}

render()
back_half(30)
left_half(30) {
    $overlap = .25;
    test_stack(extra_debug=str("Overlap ", $overlap, "mm"));
}

render()
back_half(30)
right_half(30) {
    $overlap = 0;
    test_stack(extra_debug=str("No overlap"));
}