# Front case for the 2.0" ST7789V module (GMT020-02, 8-pin)

`front_case.scad` is a parametric bezel. The module drops in face down from the back:

- the glass rests against the 1.6 mm front plate;
- the PCB corners sit on 4 standoffs, which hold it 2.2 mm back (the glass thickness);
- pins go through the corner holes. Melt the tips with a soldering iron or add a drop of glue. Set `retention="screw"` for M2 self-tapping screw posts instead.

The back is open for the header and wires.

Files:

- `front_case.stl`: the case.
- `fit_test.stl`: a 1 mm plate with the window and hole pins. Print it first (about 5 min) and lay the module on it to check the fit.

Dimensions from the GMT020-02 drawing:

| Feature | Size (mm) |
| --- | --- |
| PCB | 37.25 x 62.0 x 1.2 |
| Glass/backlight | 35.7 x 51.2, 2.2 thick |
| Active area | 30.6 x 40.8 |
| Hole spacing along the long side | 58.0 |
| Outer case | 41.75 x 66.5 x 7.0 |

Check these with calipers and change them at the top of the .scad file if needed:

- `hole_dy`: hole spacing along the short side. Default 32.25.
- `hole_d`: hole diameter. Default 2.8.
- `aa_shift_x` and `aa_shift_y`: if the lit area isn't centred on the board, move the window. The window already has 0.6 mm of slack per side.

Build:

    openscad -o front_case.stl front_case.scad
    openscad -D 'part="test"' -o fit_test.stl front_case.scad
