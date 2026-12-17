// Front case / bezel for the 2.0" ST7789V 240x320 SPI TFT module
// (GMT020-02, 8-pin, sold as AITRIP / HiLetgo / etc.), landscape orientation.
//
// The module drops in FACE DOWN from the back. Its glass rests against the
// front plate, the PCB corners sit on four standoffs, and pins (or M2 screws)
// go through the four corner holes. The back is left open for the header and
// wires, so the case can be glued, screwed, or built into a larger enclosure.
//
// Numbers below come from the GoldenMorning GMT020-02 drawing:
//   PCB 37.25 x 62.00 (+-0.2), PCB 1.2 thick, glass/backlight 35.70 x 51.20,
//   glass stack 2.20 +-0.1, active area 30.6 x 40.8, hole spacing 58 on the
//   long side. Values marked MEASURE could not be read from the drawing, so
//   check them with calipers before the final print (or print part="test").
//
// Coordinates: X = along the 62 mm side (landscape width),
//              Y = along the 37.25 mm side, Z = 0 at the front face.
//
// Render:  openscad -o front_case.stl front_case.scad
//          openscad -D 'part="test"' -o fit_test.stl front_case.scad

part = "case";          // "case" | "test" (thin plate to check window + holes)

/* ---------- module ---------- */
pcb_x   = 62.00;
pcb_y   = 37.25;
pcb_t   = 1.20;
glass_x = 51.20;        // backlight frame / glass outline
glass_y = 35.70;
glass_t = 2.20;         // front of glass to front of PCB
aa_x    = 40.80;        // active (lit) area
aa_y    = 30.60;
aa_shift_x = 0;         // MEASURE: offset of the active area centre from the
aa_shift_y = 0;         //          PCB centre (+X = away from the pin header)

hole_dx = 58.0;         // hole centre spacing along X (from drawing)
hole_dy = 32.25;        // MEASURE: hole centre spacing along Y
hole_d  = 2.8;          // MEASURE: hole diameter on the PCB

/* ---------- case ---------- */
fit        = 0.25;      // clearance per side around the PCB
wall       = 2.0;       // side wall thickness
front_t    = 1.6;       // front plate thickness
window_pad = 0.6;       // window is this much bigger than the active area per side
bevel      = 1.0;       // 45 deg chamfer on the window (front side)
back_extra = 2.0;       // wall height behind the PCB back face
corner_r   = 2.5;       // outer corner radius
post_d     = 4.6;       // standoff diameter
retention  = "pin";     // "pin" (heat-stake / glue) | "screw" (M2 self-tap) | "none"
pin_clear  = 0.35;      // pin is hole_d - pin_clear
screw_pilot = 1.7;      // pilot hole for M2 self-tapping screws

$fn = 48;

/* ---------- derived ---------- */
pocket_x = pcb_x + 2*fit;
pocket_y = pcb_y + 2*fit;
out_x    = pocket_x + 2*wall;
out_y    = pocket_y + 2*wall;
pcb_z    = front_t + glass_t;              // front face of the PCB
depth    = pcb_z + pcb_t + back_extra;
win_x    = aa_x + 2*window_pad;
win_y    = aa_y + 2*window_pad;

module rounded_box(x, y, h, r) {
    translate([-x/2, -y/2, 0]) linear_extrude(h)
        offset(r) offset(-r) square([x, y]);
}

module holes_at() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx*hole_dx/2, sy*hole_dy/2, 0]) children();
}

module window() {
    translate([aa_shift_x, aa_shift_y, 0]) {
        // straight part
        translate([-win_x/2, -win_y/2, -1]) cube([win_x, win_y, front_t + 2]);
        // chamfer opening towards the viewer
        hull() {
            translate([-(win_x)/2, -(win_y)/2, bevel - 0.01]) cube([win_x, win_y, 0.01]);
            translate([-(win_x + 2*bevel)/2, -(win_y + 2*bevel)/2, -0.01])
                cube([win_x + 2*bevel, win_y + 2*bevel, 0.01]);
        }
    }
}

module case_body() {
    difference() {
        rounded_box(out_x, out_y, depth, corner_r);
        // module pocket (everything behind the front plate)
        translate([-pocket_x/2, -pocket_y/2, front_t]) cube([pocket_x, pocket_y, depth]);
        window();
    }
    // standoffs: front plate -> PCB face, clipped so they never touch the glass
    holes_at() difference() {
        union() {
            translate([0, 0, front_t - 0.01]) cylinder(d = post_d, h = glass_t + 0.01);
            if (retention == "pin")
                translate([0, 0, pcb_z - 0.01])
                    cylinder(d = hole_d - pin_clear, h = pcb_t + back_extra + 0.01);
        }
        if (retention == "screw")
            translate([0, 0, front_t + 0.6]) cylinder(d = screw_pilot, h = depth);
    }
}

// keep the standoffs out of the glass footprint
module glass_keepout() {
    translate([-(glass_x + 2*fit)/2, -(glass_y + 2*fit)/2, front_t - 0.5])
        cube([glass_x + 2*fit, glass_y + 2*fit, glass_t + 0.5]);
}

module fit_test() {
    difference() {
        rounded_box(out_x, out_y, 1.0, corner_r);
        translate([aa_shift_x - win_x/2, aa_shift_y - win_y/2, -1]) cube([win_x, win_y, 3]);
        holes_at() translate([0, 0, -1]) cylinder(d = hole_d - pin_clear, h = 3);
    }
    // outline of the PCB as a thin rim so you can lay the module on it
    difference() {
        translate([-pocket_x/2 - 0.8, -pocket_y/2 - 0.8, 0]) cube([pocket_x + 1.6, pocket_y + 1.6, 2.0]);
        translate([-pocket_x/2, -pocket_y/2, -1]) cube([pocket_x, pocket_y, 4]);
    }
}

if (part == "test") fit_test();
else difference() { case_body(); glass_keepout_cut(); }

module glass_keepout_cut() {
    // only cut the standoffs, not the front plate or walls
    intersection() {
        glass_keepout();
        holes_at() translate([0, 0, -1]) cylinder(d = post_d + 1, h = depth + 2);
    }
}

// sanity: standoffs must not overlap the glass
assert(hole_dx/2 - post_d/2 > glass_x/2 + fit || hole_dy/2 - post_d/2 > glass_y/2 + fit,
       "standoffs overlap the glass outline - check hole_dx / post_d");
