/*
    Parametric pipe-clamp mounting block
    All dimensions in mm.

    Axes:
      X = mounting width
      Y = depth / pipe axis
      Z = height above mounting surface

    Parts:
      "assembly" = both parts in assembled positions
      "exploded" = cap lifted for inspection
      "body"     = main mounting block only
      "cap"      = cap only, mating face on Z=0

    Holes are unthreaded.
*/

/* [View] */
part = "assembly"; // [assembly, exploded, body, cap]
explode_distance = 15;

/* [Main dimensions] */
pd = 22;                   // Pipe bore diameter
pipe_clearance = 1;        // Added to diameter, not radius
w = 80;                    // Overall mounting width
d = 20;                    // Depth along pipe axis
h = 50;                    // Mounting surface to bore center TODO
base_thickness = 6;        // Straight-sided foot before taper
neck_width = 40;           // Body width at split line

/* [Cap] */
cap_width = 40;
cap_rise = 17;             // Bore center to cap's outer crown
split_gap = 0.5;           // Total gap between body and cap

/* [Outer mounting holes] */
mount_spacing = 65;       // Center-to-center
mount_hole_d = 5;
mount_counterbore_d = 10;
mount_head_seat_thickness = 3;

/* [Inner clamp screws] */
clamp_spacing = 32;          // Center-to-center
clamp_hole_d = 3.5;          // Clearance through cap
clamp_counterbore_d = 7;     // Screw-head recess diameter

// Material between cap mating face and screw-head seat.
// Counterbores open upward through the curved cap surface.
cap_head_seat_thickness = 3;

// Blind receiving holes opening on the main body's top face.
// Estimated pilot diameter: adjust for your fastening method.
body_clamp_hole_d = 4; // For M3 threaded brass insert
body_clamp_hole_depth = 20;

/* [Resolution] */
$fn = 100;

/* [Hidden] */
eps = 0.02;
bore_d = pd + pipe_clearance;
body_top = h - split_gap / 2;
cap_bottom = h + split_gap / 2;


// Extrude a 2D X/Z profile symmetrically along Y.
module profile_extrusion() {
    rotate([90, 0, 0])
        linear_extrude(height = d, center = true)
            children();
}


// Pipe bore, axis along Y.
module pipe_bore() {
    translate([0, 0, h])
        rotate([90, 0, 0])
            cylinder(
                d = bore_d,
                h = d + 2 * eps,
                center = true
            );
}


// A hole starting on the underside, pointing upward.
module underside_hole(x, hole_d, cb_d, cb_depth, length) {
    translate([x, 0, -eps]) {
        cylinder(d = hole_d, h = length + 2 * eps);
        cylinder(d = cb_d, h = cb_depth + eps);
    }
}

module body() {
    difference() {
        profile_extrusion()
            polygon(points = [
                [-w / 2, 0],
                [ w / 2, 0],
                [ w / 2, base_thickness],
                [ neck_width / 2, body_top],
                [-neck_width / 2, body_top],
                [-w / 2, base_thickness]
            ]);

        pipe_bore();

        // Outer mounting holes:
        // narrow clearance hole through the bottom,
        // larger counterbore opening through the sloping top.
        for (x = [-mount_spacing / 2, mount_spacing / 2]) {
            translate([x, 0, -eps])
                cylinder(
                    d = mount_hole_d,
                    h = h + cap_rise + 2 * eps
                );

            translate([x, 0, mount_head_seat_thickness])
                cylinder(
                    d = mount_counterbore_d,
                    h = h + cap_rise + eps
                );
        }

        // Blind receiving holes drilled down from the split face.
        for (x = [-clamp_spacing / 2, clamp_spacing / 2])
            translate([
                x,
                0,
                body_top - body_clamp_hole_depth
            ])
                cylinder(
                    d = body_clamp_hole_d,
                    h = body_clamp_hole_depth + eps
                );
    }
}

// Upper half-ellipse, clipped to leave the split gap.
module cap_profile() {
    intersection() {
        translate([0, h])
            scale([cap_width / 2, cap_rise])
                circle(r = 1);

        translate([-cap_width / 2 - eps, cap_bottom])
            square([
                cap_width + 2 * eps,
                cap_rise + eps
            ]);
    }
}

module cap() {
    difference() {
        profile_extrusion()
            cap_profile();

        pipe_bore();

        for (x = [-clamp_spacing / 2, clamp_spacing / 2]) {
            // Screw clearance through the cap.
            translate([x, 0, cap_bottom - eps])
                cylinder(
                    d = clamp_hole_d,
                    h = cap_rise + 2 * eps
                );

            // Top-entry counterbore with a flat head seat.
            // Extends above the crown to cut the curved surface.
            translate([
                x,
                0,
                cap_bottom + cap_head_seat_thickness
            ])
                cylinder(
                    d = clamp_counterbore_d,
                    h = cap_rise + eps
                );
        }
    }
}


// Basic parameter checks.
assert(bore_d > 0, "Pipe diameter must be positive.");
assert(body_top > base_thickness,
       "Bore center is too low for this base thickness.");
assert(neck_width > bore_d,
       "Neck must be wider than the pipe bore.");
assert(cap_width > bore_d && cap_rise > bore_d / 2,
       "Cap must extend beyond the pipe bore.");
assert(split_gap >= 0 && split_gap < bore_d,
       "Invalid split gap.");


// Output selection.
if (part == "body") {
    body();

} else if (part == "cap") {
    // Flat mating face rests on the build plate.
    translate([0, 0, -cap_bottom])
        cap();

} else if (part == "exploded") {
    color("LightSlateGray")
        body();

    color("Orange")
        translate([0, 0, explode_distance])
            cap();

} else {
    color("LightSlateGray")
        body();

    color("Orange")
        cap();
}
