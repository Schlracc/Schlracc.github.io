// Two-part case for the 2.0" ST7789V 240x320 SPI TFT (GMT020-02, 8-pin),
// landscape, with an ESP32 board, a LiPo cell, a USB-C hole and a 6x6 button.
//
//  FRONT CAP: window + bezel. Four solid locating PINS stand on short
//             standoffs; they pass through the module's mounting holes.
//  BACK BOX:  plugs into the cap with a friction lip. Four corner pillars
//             press the module PCB onto the standoffs and take the pin tips.
//             Holds the board cradle (USB-C lined up with the side hole), the
//             battery bay and the tactile switch holder.
//
// Frame: X = along the 62 mm side, Y = along the 37.25 mm side,
//        Z = 0 at the front face, increasing toward the back.
// Render: openscad -D 'part="front"'    -o front_cap.stl st7789_case.scad
//         openscad -D 'part="back"'     -o back_box.stl  st7789_case.scad
//         openscad -D 'part="fit_test"' -o fit_test.stl  st7789_case.scad

// why: user asked for an alternate where the M3 screws go in from the back and the inserts sit
// in the front cap, so the front face has no screw holes
variant = "front_screws";   // "front_screws": M3 through the front into inserts in the box
                            // "alt1": M3 from the back into inserts in the front cap
alt1 = variant == "alt1";
part = "assembly";      // "front" | "back" | "clip" | "assembly" | "fit_test" (also "back_asm", "clips_asm")

/* ================= display module (GMT020-02) ================= */
pcb_x   = 62.00;        // PCB length (+-0.2)
pcb_y   = 37.25;        // PCB width  (+-0.2)
pcb_t   = 1.20;
glass_x = 51.20;        // glass / backlight outline (+-0.1)
glass_y = 35.70;
glass_t = 2.20;         // front of glass to front of PCB (+-0.1)
glass_off_x = 0.20;     // glass centre offset from PCB centre (+X = away from header):
                        // 5.6 from the header edge, 5.2 from the other
aa_x    = 40.80;        // active area
aa_y    = 30.60;
aa_off_x = -2.56;       // active-area centre offset from PCB centre: the active area
                        // starts 8.04 from the header edge (a 7.96 ledge at the far end)
aa_off_y = 0;

// Mounting holes, from GoldenMorning's GMT020-02 drawing:
//   dia 2.50, centres 58.00 apart along the 62 side (2.0 from each end) and
//   28.00 apart along the 37.25 side (4.5 / 4.75 from the long edges).
hole_dx = 58.00;        // hole centre spacing along X
hole_dy = 28.00;        // hole centre spacing along Y
hole_d  = 2.50;         // PCB mounting hole diameter
header_side = -1;       // which short end the 8-pin header is on (-1 = -X, +1 = +X)
header_depth = 8.7;     // how far header pins stick out of the PCB back (0 if removed)

/* ================= case ================= */
fit     = 0.30;         // clearance around PCB / parts
// why: user prints with a 0.4 mm nozzle; keep every wall a multiple of 0.4
line_w  = 0.4;
wall    = 2.0;          // 5 lines
front_t = 1.6;
window_pad = 0.6;       // window larger than the active area, per side
// why: user asked to open the window ~2 mm on the side away from the header
// to show a strip of the panel border (it looks cool)
window_extra_far = 4.0; // extra window opening on the end away from the header
bevel   = 1.0;
corner_r = 3.0;
front_round = 1.0;      // rounded front edge of the cap (facets = false)
// why: user asked for a faceted, cut-stone look instead of rounded edges
facets   = true;        // flat 45-degree facet cuts on every edge and corner
corner_c = 1.6;         // vertical corner cut (keeps 1.6 mm = 4 lines of wall at the corner)
front_c  = 1.2;         // facet around the front face
back_c   = 1.2;         // facet around the back face
usb_c    = 1.0;         // corner cuts on the USB-C slot (still clears the rounded receptacle)
pin_d   = 2.25;         // solid locating PIN diameter for the 2.5 mm holes (0.125 per side:
                        // covers the drawing's +-0.1 tolerance and a 0.125 hole offset)
standoff_d = 4.4;     // kept just clear of the side walls
// why: user reported the screen could not seat fully; longer pins, and no clamp posts in the box
pin_tip  = 4.0;         // pin length beyond the PCB back (lip is notched around the tips)
back_pillars = false;   // old clamp posts in the back box that pressed on the PCB
lip_t    = 1.2;         // friction lip
lip_len  = 2.0;          // lip stops 3 mm behind the PCB, clear of the 2.5 mm header body
lip_root = 1.4;         // height of the 45-degree root that joins the lip to the walls
lip_fit  = 0.15;        // per side; raise to 0.2-0.25 if the box is hard to push in
cap_extra = 5.0;        // cap wall height behind the PCB back face (lip goes in here)

/* ================= M3 screws + heat inserts ================= */
// why: user wants to hold the case together with M3 screws through the front into
// heat-set inserts in the back box, one beside each PCB mounting hole.
screws        = true;
side_extra    = 6.0;    // extra width on each short end (wall there = 2.0 + 6.0 = 8.0 = 20 lines)
screw_clear_d = 3.4;    // M3 clearance through the front cap
screw_head_d  = 5.8;    // counterbore for an M3 socket head (5.5 mm)
screw_head_h  = 3.2;    // head sits flush with the front
insert_d      = 4.0;    // hole for an M3 x 5.7 mm (4.6 OD) heat insert
insert_depth  = 6.4;    // leaves 2.1 mm behind the insert
// alt1 (screws from the back): the insert goes into the cap from its mating face
cap_insert_depth = 6.4; // leaves 3.6 mm of solid front, so the face shows no mark
back_screw_len   = 10;  // M3 x 10 socket head: about 5 mm into the insert

/* ================= electronics ================= */
board_l = 21.0;  board_w = 17.8;  board_t = 1.0;   // Seeed XIAO ESP32-S3/C3/C6
port_h  = 3.3;   port_overhang = 1.0;              // USB-C receptacle
standoff = 2.0;                                    // back wall to board
battery = [30, 30, 6];                             // 603030 LiPo (~600 mAh). Max about 31 x 31 here:
                                                   // the -X corner pillars limit the length
usb_flush = true;       // true: the USB-C receptacle face sits flush with the outside
                        // wall, in a clean rounded slot (the board end tucks into a
                        // hidden pocket in the wall). false: the older recessed hole.
usb_rcpt = [8.94, 3.26];// USB-C receptacle outline (w x h)
usb_slot_fit = 0.25;    // clearance per side around the receptacle
usb_hole = [12.5, 7.0]; // only used when usb_flush = false
usb_thin = 1.2;         // only used when usb_flush = false
btn_x = 20;             // button position along X (over the board, clear of the battery)
btn_side = 1;           // +1 = +Y long wall, -1 = -Y
btn_body = 6.0; btn_body_h = 3.5; btn_stem_hole = 4.2; btn_thin = 1.6;

/* ================= apron clips ================= */
// Two spring clips on the back, root at the top (button) edge, open at the
// bottom: the case slides down over an apron's top edge or pocket hem.
clips      = true;
clip_x     = 18;        // clip centres at +-clip_x
clip_w     = 8.8;       // clip width (22 lines)
clip_t     = 2.0;       // spring thickness (PLA strain ~0.6% for a 1.4 mm opening)
clip_gap   = 2.0;       // gap between spring and case back
clip_bump  = 1.3;       // grip ridge height (leaves 0.7 mm at the ridge)
clip_root  = 5;         // length of the solid root block
clip_top   = 19.0;      // top of the clip (case edge is at out_y/2)
clip_bot   = -16.0;     // where the spring ends and the flared lip starts
clip_lip   = 3.5;       // length of the flared lip
clip_flare = 1.8;       // how far the lip bends away from the case
clip_round = 1.0;       // edge rounding on the clips
// why: printed as part of the box, the clips forced it to stand on end and the back came out rough.
// Separate clips let the box print face down (smooth back), and the clips print on their side.
clips_separate = true;
clip_pocket    = 1.2;   // depth of the glue pocket in the back (leaves 0.8 mm of wall)
clip_pocket_fit = 0.15; // clearance around the foot
clip_foot      = 7;     // length of the foot / root block when separate

$fn = 48;

/* ================= derived ================= */
pocket_x = pcb_x + 2*fit;
pocket_y = pcb_y + 2*fit;
out_x = pocket_x + 2*wall + (screws ? 2*side_extra : 0);
out_y = pocket_y + 2*wall;
pcb_front = front_t + glass_t;
pcb_back  = pcb_front + pcb_t;
split_z   = pcb_back + cap_extra;              // cap ends / box begins
// everything behind the header tips (battery & board sit on the back wall)
// why: user asked for ~4 mm less space between the screen and the battery
cavity_trim = 4.0;
z_in   = max(pcb_back + header_depth + 0.8 + battery[2] - cavity_trim,
             split_z + btn_body + fit + 0.1);   // the 6x6 switch must still fit in the box
z_back = z_in + 2.0;
port_z = z_in - standoff - board_t - port_h/2;
xi1 = pocket_x/2; xi0 = -pocket_x/2; yi1 = pocket_y/2; yi0 = -pocket_y/2;
bx1 = usb_flush ? out_x/2 - 0.01 : xi1 - 0.01;   // receptacle face (flush: = outer wall)
screw_x = xi1 + 1.4 + insert_d/2;             // screw centres at (+-screw_x, +-hole_dy/2)
bx0 = bx1 - board_l - port_overhang - fit;
by0 = -board_w/2 - fit; by1 = board_w/2 + fit;

cr = facets ? corner_c : corner_r;
// rectangle with its four corners cut flat (legs c)
module oct2(x, y, c) {
    polygon([[-x/2 + c, -y/2], [x/2 - c, -y/2], [x/2, -y/2 + c], [x/2, y/2 - c],
             [x/2 - c, y/2], [-x/2 + c, y/2], [-x/2, y/2 - c], [-x/2, -y/2 + c]]);
}
module rbox(x, y, z0, z1, r) {
    translate([0, 0, z0]) linear_extrude(z1 - z0)
        if (facets) oct2(x, y, r); else offset(r) offset(-r) square([x, y], center = true);
}
// thin slab of the faceted outline, inset by d (for hulling a facet)
module oslab(z, d) {
    translate([0, 0, z]) linear_extrude(0.01) offset(delta = -d) oct2(out_x, out_y, cr);
}
// box with all edges rounded to r (hull of 8 spheres)
module rcube(x0, x1, y0, y1, z0, z1, r) {
    if (facets) {
        // all 12 edges cut flat at 45 degrees
        a0 = min(x0,x1); a1 = max(x0,x1); b0 = min(y0,y1); b1 = max(y0,y1); c0 = min(z0,z1); c1 = max(z0,z1);
        e = 0.01;   // keeps a block from collapsing to zero thickness
        hull() {
            cube2(a0 + r, max(a0 + r + e, a1 - r), b0 + r, max(b0 + r + e, b1 - r), c0, c1);
            cube2(a0 + r, max(a0 + r + e, a1 - r), b0, b1, c0 + r, max(c0 + r + e, c1 - r));
            cube2(a0, a1, b0 + r, max(b0 + r + e, b1 - r), c0 + r, max(c0 + r + e, c1 - r));
        }
    } else hull() for (x = [min(x0,x1) + r, max(x0,x1) - r], y = [min(y0,y1) + r, max(y0,y1) - r],
                z = [min(z0,z1) + r, max(z0,z1) - r])
        translate([x, y, z]) sphere(r = r, $fn = 24);
}
module screws_at() {
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx*screw_x, sy*hole_dy/2, 0]) children();
}
module holes_at() {
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx*hole_dx/2, sy*hole_dy/2, 0]) children();
}
module cube2(x0, x1, y0, y1, z0, z1) {
    translate([min(x0,x1), min(y0,y1), min(z0,z1)])
        cube([abs(x1-x0), abs(y1-y0), abs(z1-z0)]);
}

/* ---------------- front cap ---------------- */
module window() {
    wx = aa_x + 2*window_pad; wy = aa_y + 2*window_pad;
    e = window_extra_far;
    x0 = -wx/2 - (header_side > 0 ? e : 0); x1 = wx/2 + (header_side < 0 ? e : 0);
    translate([aa_off_x, aa_off_y, 0]) {
        cube2(x0, x1, -wy/2, wy/2, -1, front_t + 1);
        hull() {
            cube2(x0, x1, -wy/2, wy/2, bevel - 0.01, bevel);
            cube2(x0-bevel, x1+bevel, -wy/2-bevel, wy/2+bevel, -0.01, 0);
        }
    }
}
// cap outline with a rounded front edge (quarter-circle steps, hulled)
module cap_shell() {
    if (facets) hull() {
        rbox(out_x, out_y, front_c, split_z, cr);
        oslab(0, front_c);
    } else hull() {
        rbox(out_x, out_y, front_round, split_z, corner_r);
        for (i = [0 : 6]) {
            a = 90 * i / 6;
            inset = front_round * (1 - cos(a));
            z = front_round * (1 - sin(a));
            rbox(out_x - 2*inset, out_y - 2*inset, z, z + 0.01, corner_r - inset);
        }
    }
}
module front_cap() {
    difference() {
        cap_shell();
        cube2(xi0, xi1, yi0, yi1, front_t, split_z + 1);
        window();
        if (screws && !alt1) screws_at() {
            translate([0, 0, -1]) cylinder(d = screw_clear_d, h = split_z + 2, $fn = 32);
            translate([0, 0, -1]) cylinder(d = screw_head_d, h = screw_head_h + 1, $fn = 6*8);
        }
        if (screws && alt1) screws_at()
            translate([0, 0, split_z - cap_insert_depth]) cylinder(d = insert_d, h = cap_insert_depth + 0.01, $fn = 32);
    }
    holes_at() {
        translate([0, 0, front_t - 0.01]) cylinder(d = standoff_d, h = glass_t + 0.01);
        // solid locating pin, sized to the PCB hole, with a lead-in chamfer
        translate([0, 0, pcb_front - 0.01]) cylinder(d = pin_d, h = pcb_t + pin_tip - 0.5 + 0.01);
        translate([0, 0, pcb_back + pin_tip - 0.5]) cylinder(d1 = pin_d, d2 = pin_d - 0.8, h = 0.5);
    }
}

/* ---------------- back box ---------------- */
module back_box() {
    lx = pocket_x - 2*lip_fit; ly = pocket_y - 2*lip_fit;
    difference() {
        union() {
            // shell with chamfered back edge
            hull() {
                rbox(out_x, out_y, split_z, z_back - (facets ? back_c : 1), cr);
                if (facets) oslab(z_back - 0.01, back_c);
                else rbox(out_x - 2, out_y - 2, z_back - 0.01, z_back, corner_r - 1);
            }
            // friction lip into the cap, stopping clear of the header body
            rbox(lx, ly, split_z - lip_len, split_z + 0.01, 0.5);
        }
        // inside: under the lip, then full pocket
        rbox(lx - 2*lip_t, ly - 2*lip_t, split_z - lip_len - 1, split_z + 0.5, 0.5);
        // why: the lip is narrower than the pocket, so it needs a 45-degree root to join it to the
        // walls (it used to hang on the corner posts, and floated once those were removed)
        hull() {
            rbox(lx - 2*lip_t, ly - 2*lip_t, split_z - 0.01, split_z, 0.5);
            cube2(xi0, xi1, yi0, yi1, split_z + lip_root, split_z + lip_root + 0.01);
        }
        cube2(xi0, xi1, yi0, yi1, split_z + lip_root, z_in);
        // no lip or root across the switch: it would sit in the switch's space
        cube2(btn_x - btn_body/2 - fit, btn_x + btn_body/2 + fit, btn_side*(pocket_y/2 - 2.5), btn_side*pocket_y/2,
              split_z - lip_len - 1, split_z + lip_root + 0.01);
        // the wider end wall: open a bay for the XIAO out to 2 mm from the outside
        cube2(xi1 - 1, out_x/2 - wall, by0, by1, split_z, z_in);
        if (screws && !alt1) screws_at() translate([0, 0, split_z - 0.01]) cylinder(d = insert_d, h = insert_depth + 0.01, $fn = 32);
        if (screws && alt1) screws_at() {
            seat = split_z + back_screw_len - 5.0;   // head seat: leaves 5 mm of thread in the insert
            translate([0, 0, split_z - 0.01]) cylinder(d = screw_clear_d, h = z_back - split_z + 1, $fn = 32);
            translate([0, 0, seat]) cylinder(d = screw_head_d, h = z_back - seat + 1, $fn = 6*8);
        }
        // why: user asked to drop the friction lip where the XIAO sits so it slides in and out easily
        cube2(xi1 - lip_t - lip_fit - 0.5, xi1 + 0.5, by0 - 0.4, by1 + 0.4, split_z - lip_len - 1, split_z + 0.01);
        cube2(xi1 - lip_t - lip_fit - 0.5, xi1, by0 - 0.4, by1 + 0.4, split_z - 1, split_z + lip_root + 0.01);
        // notches in the lip for the longer locating pins
        // why: user flagged the thin (0.6 mm) sliver of lip left outside each round notch as a
        // print failure point, so each notch runs out through the lip as an open slot
        for (sx = [-1, 1], sy = [-1, 1]) hull() {
            translate([sx*hole_dx/2, sy*hole_dy/2, pcb_back]) cylinder(d = pin_d + 0.8, h = split_z - pcb_back + 0.01, $fn = 32);
            translate([sx*(xi1 + 0.5), sy*hole_dy/2, pcb_back]) cylinder(d = pin_d + 0.8, h = split_z - pcb_back + 0.01, $fn = 32);
        }
        if (usb_flush) {
            // clean rounded slot, just the receptacle outline plus clearance
            sw = usb_rcpt[0] + 2*usb_slot_fit; sh = usb_rcpt[1] + 2*usb_slot_fit;
            translate([xi1 - 1, 0, port_z]) rotate([0, 90, 0])
                linear_extrude(out_x/2 - xi1 + 2)
                    if (facets) oct2(sh, sw, usb_c);   // local x = height, y = width
                    else hull() for (sy = [-1, 1]) translate([0, sy*(sw - sh)/2]) circle(d = sh);
            // hidden pocket: the board end (and its boot/reset buttons) tuck into the wall
            pf = z_in - standoff - board_t;
            // leaves a 0.8 mm (2-line) skin around the slot
            cube2(xi1 - 1, out_x/2 - 2*line_w, by0, by1,
                  pf - port_h - 0.2, z_in - standoff + 0.3);
        } else {
            cube2(xi1 - 1, out_x/2 + 1, -usb_hole[0]/2, usb_hole[0]/2, port_z - usb_hole[1]/2, port_z + usb_hole[1]/2);
            cube2(out_x/2 - (wall - usb_thin), out_x/2 + 1, -usb_hole[0]/2 - 1.2, usb_hole[0]/2 + 1.2,
                  port_z - usb_hole[1]/2 - 1.2, port_z + usb_hole[1]/2 + 1.2);
        }
        button_cuts();
        if (clips && clips_separate) clip_pockets();
    }
    // clamp pillars: press the PCB onto the standoffs, receive the pin tips
    // Each pillar is joined to the corner walls. In front of the split it is
    // trimmed to the lip outline so it slides into the cap without touching it.
    if (back_pillars) for (sx = [-1, 1], sy = [-1, 1]) difference() {
        union() {
            intersection() {
                pillar(sx, sy);
                cube2(-lx/2, lx/2, -ly/2, ly/2, pcb_back, split_z + 0.5);
            }
            intersection() {
                pillar(sx, sy);
                cube2(-out_x/2, out_x/2, -out_y/2, out_y/2, split_z, z_in + 0.1);
            }
        }
        translate([sx*hole_dx/2, sy*hole_dy/2, pcb_back - 1]) cylinder(d = pin_d + 0.5, h = pin_tip + 1.5);
    }
    cradle();
    if (battery_fences) battery_fence();
    button_holder();
    if (clips && !clips_separate) for (sx = [-1, 1]) apron_clip(sx*clip_x);
}

// keyed glue pockets for the separate clips
module clip_pockets() {
    f = clip_pocket_fit;
    for (sx = [-1, 1])
        cube2(sx*clip_x - clip_w/2 - f, sx*clip_x + clip_w/2 + f,
              clip_top - clip_foot - f, clip_top + f, z_back - clip_pocket - 0.05, z_back + 1);
}

module apron_clip(cx) {
    z0 = z_back + clip_gap;               // inner face of the spring
    x0 = cx - clip_w/2; x1 = cx + clip_w/2;
    // why: a separate clip prints on its side; a 1 mm cut would leave no flat face on the 2 mm spring
    r = clips_separate ? 2*line_w/2 : clip_round;
    // root block: sunk into the back wall, or a foot that glues into a pocket
    if (clips_separate)
        rcube(x0, x1, clip_top - clip_foot, clip_top, z_back - clip_pocket, z0 + clip_t, 0.4);
    else
        rcube(x0, x1, clip_top - clip_root, clip_top, z_back - 1.5, z0 + clip_t, r);
    // spring strip
    rcube(x0, x1, clip_bot - r, clip_top, z0, z0 + clip_t, r);
    // flared lip: guides the fabric in
    hull() {
        rcube(x0, x1, clip_bot - 2*r, clip_bot, z0, z0 + clip_t, r);
        rcube(x0, x1, clip_bot - clip_lip, clip_bot - clip_lip + 2*r, z0 + clip_flare, z0 + clip_flare + clip_t, r);
    }
    // grip ridge on the inside, near the tip
    translate([x0 + 0.6, clip_bot + 4, z0 + 0.01]) rotate([0, 90, 0])
        intersection() {
            cylinder(r = clip_bump, h = clip_w - 1.2, $fn = facets ? 6 : 32);
            translate([0, -clip_bump, 0]) cube([clip_bump, 2*clip_bump, clip_w - 1.2]);
        }
}

module pillar(sx, sy) {
    hull() {
        translate([sx*hole_dx/2, sy*hole_dy/2, pcb_back + 0.05]) cylinder(d = standoff_d, h = z_in - pcb_back);
        translate([sx*(pocket_x/2 + 0.5) - (sx > 0 ? 0.01 : 0), sy*hole_dy/2 - standoff_d/2, pcb_back + 0.05])
            cube([0.01, standoff_d, z_in - pcb_back]);
    }
}

end_stop_gap = 0.6;
// why: user found the stop behind the XIAO and the battery corner fences made it harder to fit things
end_stop = false;
battery_fences = false;
module cradle() {
    pf = z_in - standoff - board_t;        // board front face
    for (e = [[by0, by0 + 1.6, by0 - 1.6], [by1 - 1.6, by1, by1 + 1.6]]) {
        cube2(bx0, bx1, e[0], e[1], z_in - standoff, z_in + 0.1);           // ledge
        cube2(bx0, bx1, e[2] < e[0] ? e[2] : e[1], e[2] < e[0] ? e[0] : e[2], pf - 1.5, z_in + 0.1);
    }
    // why: user asked for 0.4-0.8 mm more room to drop the XIAO in; the stop moves back 0.6 mm
    g = end_stop_gap;
    if (end_stop) cube2(bx0 - 1.6 - g, bx0 - g, by0 - 1.6, by1 + 1.6, pf - 1.5, z_in + 0.1);     // end stop
}

module battery_fence() {
    L = battery[0] + 2*fit; W = battery[1] + 2*fit;
    ax1 = bx0 - 1.6 - 1.0; ax0 = ax1 - L;
    ay0 = -W/2; ay1 = W/2;
    for (sx = [0, 1], sy = [0, 1]) {
        xa = sx ? ax1 : ax0; ya = sy ? ay1 : ay0;
        dx = sx ? 1 : -1;  dy = sy ? 1 : -1;
        cube2(xa, xa + dx*1.2, ya + dy*1.2, ya - dy*6, z_in - 2, z_in + 0.1);
        cube2(xa + dx*1.2, xa - dx*6, ya, ya + dy*1.2, z_in - 2, z_in + 0.1);
    }
}

function btn_z() = (split_z + z_in)/2;
module button_cuts() {
    s = btn_side; yo = s*out_y/2; yt = yo - s*btn_thin; h = btn_body/2 + fit/2; bz = btn_z();
    cube2(btn_x - h, btn_x + h, yt, s*pocket_y/2 - s*0.01, bz - h, bz + h);
    hs = btn_stem_hole/2;
    cube2(btn_x - hs, btn_x + hs, yo + s, yt - s*0.5, bz - hs, bz + hs);
}
module button_holder() {
    s = btn_side; yo = s*out_y/2; yt = yo - s*btn_thin; h = btn_body/2 + fit/2; bz = btn_z();
    yin = s*pocket_y/2; ybody = yt - s*btn_body_h; ybar = ybody - s*1.6; ci = 4.0;
    for (xs = [[btn_x - ci - 1.6, btn_x - ci], [btn_x + ci, btn_x + ci + 1.6]])
        cube2(xs[0], xs[1], yin, ybar, bz - h, z_in + 0.1);                   // cheeks
    cube2(btn_x - ci - 1.6, btn_x + ci + 1.6, yin, ybody, bz + h, z_in + 0.1); // floor
    // why: backing bar removed at the user's request; they glue the switch in from the top edge
}

if (part == "front") front_cap();
else if (part == "back") translate([0, 0, z_back + (clips && !clips_separate ? clip_gap + clip_t + clip_flare : 0)]) rotate([180, 0, 0]) back_box();
else if (part == "clip")      // one clip, lying on its side for printing (make two)
    translate([0, 0, clip_w/2]) rotate([0, -90, 0]) translate([-clip_x, 0, 0]) apron_clip(clip_x);
else if (part == "clips_asm") for (sx = [-1, 1]) apron_clip(sx*clip_x);
else if (part == "back_asm") back_box();
else if (part == "fit_test") {   // quick print: bezel + standoffs + pins, low walls
    difference() {
        rbox(out_x, out_y, 0, front_t + 1.5, cr);
        cube2(xi0, xi1, yi0, yi1, front_t, 10);
        window();
    }
    holes_at() {
        translate([0, 0, front_t - 0.01]) cylinder(d = standoff_d, h = glass_t + 0.01);
        translate([0, 0, pcb_front - 0.01]) cylinder(d = pin_d, h = pcb_t + pin_tip - 0.5 + 0.01);
        translate([0, 0, pcb_back + pin_tip - 0.5]) cylinder(d1 = pin_d, d2 = pin_d - 0.8, h = 0.5);
    }
}
else { color("tomato") front_cap(); color("steelblue") back_box(); if (clips && clips_separate) color("gold") for (sx = [-1, 1]) apron_clip(sx*clip_x); }

echo(str("Case ", out_x, " x ", out_y, " x ", z_back, " mm (", z_back + (clips ? clip_gap + clip_t + clip_flare : 0), " with clips); pin d = ", pin_d,
         " mm; USB-C centre ", z_back - port_z, " mm from back face"));
