# Flat back box for the "ILI9341 SPI LCD Touch Display Stand v13" case

`make_back.py` takes the original `.3mf` and does three things:

- keeps the **front cap exactly as it is**;
- keeps the part of the old stand that the cap plugs onto: the flat rim plate and the four M3 screw tabs that clamp the display;
- swaps the tilted wedge for a flat box with these features:

| Feature | Where | Notes |
| --- | --- | --- |
| ESP32 board cradle | against the +X short wall | Ledges, side guides and an end stop. The board's parts/USB side faces the display. |
| USB-C hole | in that short wall | 12.5 x 7 mm. The wall is thinned to 1.2 mm around it so the plug seats fully. |
| Battery bay | next to the board | Low corner fences; hold the cell with double-sided tape. If the cell is too long it turns 90 degrees automatically. |
| 6x6 mm tactile switch | in the +Y long wall | Square plunger hole. The switch drops into its holder from the open side and the legs point inward for wiring. Use a **6x6x7 or taller** switch: a 7 mm one sticks out 1.9 mm, an 8 mm one 2.9 mm. |

The case is 92 x 56 x 34.4 mm overall (cap 15 mm plus box).

Set the board at the top of the script:

- `BOARD = "xiao"`: XIAO ESP32-S3 / C3 / C6.
- `"feather"`: Adafruit Feather ESP32 boards.
- `"firebeetle"`: DFRobot FireBeetle 2. Needs a battery under about 22 mm long, or a deeper `CAVITY`.
- `"custom"`: enter your board's length, width and thickness.

You can also change the battery size, the cavity depth, the button position and side, and the hole sizes.

    pip install trimesh numpy shapely manifold3d lxml networkx
    python make_back.py ILI9341_SPI_LCD_Touch_Display_Stand_v13.stl.3mf out/

Outputs:

- `cap_front.stl`: unchanged.
- `back_box.stl`: laid back-down for printing, no supports needed.
- `case_parts.3mf`: both parts on one plate.
- `asm_*.stl`: both parts in their assembled positions, for previews.

The generated meshes aren't committed here because they're derived from someone else's model.
