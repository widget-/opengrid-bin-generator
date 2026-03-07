include <./distributors.scad>

module back_half(size=1000) {
    difference() {
        children();

        fwd(size/4)
        cube([size, size/2, size], center=true);
    }
}