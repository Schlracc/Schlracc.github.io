# 2.0" ST7789 (GMT020-02) case with ESP32, battery, USB-C and button

Two printed parts, made from `st7789_case.scad`:

| File | What it is | Print |
| --- | --- | --- |
| `front_cap.stl` | Bezel and window. Four solid ⌀2.25 mm locating pins go through the module's mounting holes. | Face down, no supports |
| `back_box.stl` | Push-fit box. Corner pillars clamp the PCB and take the pin tips. Has an ESP32 cradle with a USB-C hole, a battery bay, a 6x6 button holder and two apron clips. | Standing on the end opposite the USB-C hole, with supports |
| `2in_display_case_apron_clips.3mf` | Both parts on one plate, ready for Bambu Studio / OrcaSlicer / PrusaSlicer. The cap prints face down. The box stands on its end so the clip springs are printed along their length, with tree supports for a few small inside ledges. | |
| `fit_test.stl` | Low bezel with standoffs and pins only (~10 min). Print this first to check the pins and the window. | Face down |

The case is 66.6 x 41.85 x 22.5 mm.

## Module dimensions

From GoldenMorning's GMT020-02 drawing:
<https://goldenmorninglcd.com/wp-content/uploads/2023/08/Drawing2.0-inch-TFT.webp>
and spec sheet:
<https://goldenmorninglcd.com/wp-content/uploads/2023/08/GMT020-02.pdf>

| Feature | Value (mm) |
| --- | --- |
| PCB | 62.00 x 37.25 x 1.20 (±0.2) |
| Mounting holes | **⌀2.50**. Centres 58.00 apart along the 62 mm side (2.0 from each end) and 28.00 apart along the 37.25 mm side (4.5 / 4.75 from the long edges). |
| Pins | ⌀2.25. That leaves 0.125 per side for the ±0.1 tolerance and the small left/right asymmetry. |
| Glass/backlight | 51.20 x 35.70. 5.6 from the header edge, 5.2 from the other end. |
| Glass to PCB front face | 2.20 |
| Active area | 40.80 x 30.60. Starts 8.04 from the header edge; centred left to right. |
| Header | Rear side, pin row 2.8 from the short edge. Glass front to pin tips is 12.10 max. |

Other "2.0 inch SPI" modules are not the same board. For example, LCDwiki's MSP2008 has ⌀2.0 holes 2.5 mm from the edges. **Check your holes with calipers** before the final print. If they differ, change `hole_d`, `pin_d`, `hole_dx` and `hole_dy`.

## Apron clips

Two spring clips on the back, with the root at the top (button) edge and the open end at the bottom. Slide the case down over an apron's top edge or pocket hem.

- Each clip is 9 mm wide and 2 mm thick, with a 2 mm gap to the case.
- A small ridge near the tip narrows the gap to 0.7 mm to grip the fabric.
- A flared lip guides the fabric in.
- All clip edges are rounded to 1 mm (`clip_round`), and the cap has a 1 mm rounded front edge (`front_round`).
- Change `clip_*` in the .scad to adjust them, or set `clips = false` to remove them.
- The case is 28.3 mm deep including the clips.

## Electronics

- **Board:** defaults to a Seeed XIAO ESP32-S3/C3/C6 (21 x 17.8 mm). For another board, change `board_l`, `board_w` and `board_t`. Its USB-C port lines up with the 12.5 x 7 mm hole in the +X end wall. The wall is thinned to 1.2 mm there so the plug seats fully.
- **Battery:** up to about 31 x 31 x 6 mm, for example a 603030 (~600 mAh) LiPo. Stick it down with double-sided tape. It sits behind the header pin tips.
- **Button:** a 6x6 mm tactile switch. Use a **6x6x7 or taller** one: a 7 mm switch sticks out 1.9 mm, an 8 mm one 2.9 mm. It drops into its holder from the open side, and the legs point inward.
- **Retention:** the box is a friction fit (`lip_fit`). Add a dot of glue if it's loose, or raise `lip_fit` if it's too tight.

## Latest changes

- **Faceted look:** every outer edge is a flat 45° cut instead of a round, like a cut stone. That covers the vertical corners (`corner_c`), the front and back faces (`front_c`, `back_c`), the clips and the USB-C slot. Set `facets = false` to go back to rounded edges.
- **0.4 mm nozzle:** walls are multiples of 0.4 mm. The case wall is 2.0, the front 1.6, the lip and battery fence 1.2, and the button cheeks and cradle 1.6. The clips are 8.8 × 2.0.
- **Flush USB-C:** the receptacle face sits flush with the outside wall, in a slot just big enough for it. The board end tucks into a hidden pocket, which leaves a 0.8 mm skin. Check `port_overhang` (1.0 mm assumed) with calipers.
- **Window:** opened 2 mm further on the end away from the header (`window_extra_far`), to show a strip of the panel's dark border.
- **Shallower:** the cavity is 4 mm shallower (`cavity_trim`). The case is 18.5 mm deep, or 24.3 mm with the clips. The header pins end 2.8 mm from the back wall, so solder the wires straight on and bend them flat; Dupont plugs won't fit.
- **Button:** the backing bar is gone, so the switch drops straight in. Glue it from the top edge.
- **Separate clips:** the apron clips are now their own pieces (`apron_clip.stl`, print 2). Each has a 7 mm foot that glues (CA or epoxy) into a 1.2 mm keyed pocket on the back. Root end goes toward the button edge. This lets the box print **face down**, so the back is the smooth bed surface. Each clip prints **on its side**, so the layers run along the spring. `name_tag_case_P1P_0.16.3mf` has all four parts set up: 0.16 mm layers, 4 walls, aligned seam, slow outer walls, a brim on the clips only and no supports on the box. Set `clips_separate = false` to get the one-piece version back.
- **M3 screws + heat inserts:** four M3 socket-head screws go through the front, one beside each screen mounting hole, into heat-set inserts in the back box. The case is 12 mm wider (78.6 mm) to make room. You need 4x M3x12 socket head screws and 4x M3 heat inserts, 5.7 mm long with a 4.6 mm OD. The insert holes are 4.0 mm wide and 6.4 mm deep, and you press the inserts in from the box's mating face. The heads sit flush in 5.8 mm counterbores.
- **Screen posts:** the front locating pins are 2 mm longer, so they stick out 4 mm behind the PCB, and the box lip is notched around them. The clamp posts in the back box are gone (`back_pillars = false`), so nothing presses on the screen's back. If it rattles, a dab of glue or foam behind the PCB holds it.

## Alternate 1: screws from the back

`alternate_1/` holds a second version, built with `variant = "alt1"`. It has the same outside size, but the front face has no screw holes. The M3 heat inserts press into the front cap from its mating face (4.0 mm holes, 6.4 mm deep, 3.6 mm of solid front left). Four **M3x10** socket-head screws go in from the back, with their heads recessed 0.5 mm below the back face. The clips are the same as in the main version.

## Both versions: open bays, anchored lip

- The stop behind the XIAO and the battery corner fences are gone (`end_stop`, `battery_fences`). Hold the board and the battery with glue or double-sided tape.
- The lip now joins the walls through a 45-degree root (`lip_root`). Files from after the back posts were removed until this change had a loose, unattached lip: don't print those. The lip is also open across the button.

## Both versions: window opened another 2 mm

- `window_extra_far` is now 4.0 mm, so more of the bottom of the screen shows. The two `*_P1P_0.16.3mf` files still have the old window; use the STLs.
