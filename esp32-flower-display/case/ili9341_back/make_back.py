"""
Flat back box for the "ILI9341 SPI LCD Touch Display Stand v13" case.

The front cap is used exactly as it is. From the original stand body, only the
part that mates with the cap is kept: the flat 1.8 mm rim plate and the four
M3 screw tabs that clamp the display. The tilted wedge is cut off and replaced
by a flat box that holds:
  * an ESP32 board with a built-in LiPo charger, with its USB-C port lined up
    with a hole in the short side wall;
  * a small flat LiPo cell;
  * a classic 6x6 mm tactile switch in the top edge, with the plunger sticking
    out through the wall.

Usage (needs: pip install trimesh numpy shapely manifold3d lxml networkx):
    python make_back.py "ILI9341_SPI_LCD_Touch_Display_Stand_v13.stl.3mf" out_dir

Outputs: cap_front.stl (unchanged cap), back_box.stl, case_parts.3mf (both,
laid flat for printing), and asm_cap.stl / asm_back.stl (assembled position, for previews).

All sizes are mm. Frame: X = long side (92), Y = short side (56),
Z = 0 at the front of the cap, increasing toward the back.
"""
import sys, os, zipfile, io
import numpy as np
import trimesh
from lxml import etree
from shapely.geometry import Polygon, box as sbox

# ------------------------------------------------------------------ settings
BOARD = "xiao"           # "xiao", "feather", "firebeetle" or "custom"
BOARDS = {
    # length (along X), width, PCB thickness, USB-C port height
    "xiao":       dict(l=21.0, w=17.8, t=1.0, port_h=3.3),  # Seeed XIAO ESP32-S3 / C3 / C6
    "feather":    dict(l=51.0, w=23.0, t=1.6, port_h=3.3),  # Adafruit Feather ESP32-S3 / V2
    "firebeetle": dict(l=60.0, w=25.4, t=1.6, port_h=3.3),  # DFRobot FireBeetle 2 ESP32-E
    "custom":     dict(l=30.0, w=20.0, t=1.6, port_h=3.3),
}
BOARD_FACE_DOWN = False  # False: parts/USB side faces the display; True: faces the back wall
BOARD_Y = 0.0            # board centre along Y (0 = middle of the short wall)
PORT_OVERHANG = 1.0      # how far the USB-C shell can stick out past the PCB edge
STANDOFF = 2.0           # gap between back wall and the board's bottom (room for pads / wires)

BATTERY = (35.0, 30.0, 6.0)   # LiPo cell L x W x T (503035 = 500 mAh); fence only, so slack is fine

CAVITY = 16.0            # inside depth of the new box behind the rim plate
WALL = 2.5               # matches the original body and cap walls
BACK = 2.0               # back wall thickness
EDGE_CHAMFER = 1.0       # chamfer on the outer back edge

USB_HOLE = (12.5, 7.0)   # width x height of the USB-C hole (fits most cable plugs)
USB_THIN_WALL = 1.2      # wall is thinned to this around the port so the plug seats fully

BTN_X = -20.0            # button position along the top edge
BTN_SIDE = +1            # +1 = +Y long wall, -1 = -Y long wall (flip if you want it on the other edge)
BTN_BODY = 6.0           # tactile switch body (6x6)
BTN_BODY_H = 3.5         # body height without the plunger
BTN_STEM_HOLE = 4.2      # square hole; fits round and square 3.5 mm plungers
BTN_THIN_WALL = 1.6      # wall thickness at the button (a 6x6x7 or taller switch sticks out)

KEEP_Z = 16.4            # cut height: everything of the original body in front of this is kept
FIT = 0.3                # general clearance
# ---------------------------------------------------------------------------

NS = {'m': 'http://schemas.microsoft.com/3dmanufacturing/core/2015/02'}
ENGINE = 'manifold'


def read_3mf(path):
    z = zipfile.ZipFile(path)
    meshes = {}
    for name in z.namelist():
        if name.startswith('3D/Objects/') and name.endswith('.model'):
            t = etree.parse(io.BytesIO(z.read(name)))
            for o in t.findall('.//m:object', NS):
                vs = o.find('.//m:vertices', NS)
                if vs is None:
                    continue
                V = np.array([[float(v.get(k)) for k in 'xyz'] for v in vs])
                F = np.array([[int(f.get(k)) for k in ('v1', 'v2', 'v3')]
                              for f in o.find('.//m:triangles', NS)])
                meshes[name] = trimesh.Trimesh(V, F, process=True)
    cfg = etree.parse(io.BytesIO(z.read('Metadata/model_settings.config')))
    offsets = {}
    for obj in cfg.findall('object'):
        md = {m.get('key'): m.get('value') for m in obj.iter('metadata')}
        offsets[md['name']] = np.array([float(md['source_offset_' + a]) for a in 'xyz'])
    return meshes, offsets


def load_parts(path):
    meshes, offsets = read_3mf(path)
    by_size = sorted(meshes.values(), key=lambda m: len(m.faces))
    cap, body = by_size[0], by_size[-1]
    cap.apply_translation(offsets['Cap_Housing_ILI9341.stl'])
    body.apply_translation(offsets['Body_Housing_ILI9341.stl'])
    # both were designed on a 50 deg slope: rotate so the display face is flat
    th = np.arctan2(0.64278761, 0.76604444)
    R = trimesh.transformations.rotation_matrix(th, [1, 0, 0])
    M = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]], float)
    for m in (cap, body):
        m.apply_transform(R)
        m.apply_transform(M)
    # centre on the cap, front face at z = 0
    c = cap.bounds.mean(axis=0)
    shift = [-c[0], -c[1], -cap.bounds[0, 2]]
    for m in (cap, body):
        m.apply_translation(shift)
    return cap, body


def prism(poly, z0, z1):
    m = trimesh.creation.extrude_polygon(poly, z1 - z0)
    m.apply_translation([0, 0, z0])
    return m


def cube(x0, x1, y0, y1, z0, z1):
    return prism(sbox(min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)), z0, z1)


def union(ms):
    return trimesh.boolean.union(ms, engine=ENGINE)


def diff(a, bs):
    return trimesh.boolean.difference([a] + list(bs), engine=ENGINE)


def build(cap, body):
    # outline of the original body (same rounded rectangle as the cap)
    sec = body.section([0, 0, 1], [0, 0, 15.8])
    p2, _ = sec.to_2D(to_2D=np.eye(4))
    outline = Polygon(max(p2.polygons_full, key=lambda p: p.area).exterior)
    inner = outline.buffer(-WALL, join_style=2)
    xi0, yi0, xi1, yi1 = inner.bounds
    xo0, yo0, xo1, yo1 = outline.bounds

    z0 = KEEP_Z - 0.2                   # overlap so the union fuses
    zin = KEEP_Z + CAVITY               # inside face of the back wall
    zb = zin + BACK                     # outside of the back

    keep = trimesh.boolean.intersection(
        [body, cube(-60, 60, -40, 40, -10, KEEP_Z)], engine=ENGINE)

    # shell with a chamfered back edge (outline is convex, so a hull is fine)
    slab_a = prism(outline, z0, zb - EDGE_CHAMFER)
    slab_b = prism(outline.buffer(-EDGE_CHAMFER, join_style=1), zb - 0.01, zb)
    shell = trimesh.convex.convex_hull(trimesh.util.concatenate([slab_a, slab_b]))
    shell = diff(shell, [prism(inner, z0 - 1, zin)])

    b = BOARDS[BOARD]
    adds, cuts = [], []

    # ---- board cradle against the +X short wall
    bx1 = xi1                            # USB end touches the inner wall
    bx0 = bx1 - b['l'] - PORT_OVERHANG - FIT
    by0, by1 = BOARD_Y - b['w'] / 2 - FIT, BOARD_Y + b['w'] / 2 + FIT
    pcb_back = zin - STANDOFF            # board face nearest the back wall
    pcb_front = pcb_back - b['t']
    if BOARD_FACE_DOWN:
        port_z = pcb_back + b['port_h'] / 2   # would collide with the floor; keep STANDOFF >= port_h
    else:
        port_z = pcb_front - b['port_h'] / 2
    # support ledges under the two long edges, side guides, and an end stop
    for y_a, y_b, out in ((by0, by0 + 1.5, by0 - 1.6), (by1 - 1.5, by1, by1 + 1.6)):
        adds.append(cube(bx0, bx1, y_a, y_b, pcb_back, zin + 0.1))            # ledge
        adds.append(cube(bx0, bx1, min(out, y_a if out < y_a else y_b),
                         max(out, y_a if out < y_a else y_b),
                         pcb_front - 1.5, zin + 0.1))                        # guide
    adds.append(cube(bx0 - 1.6, bx0, by0 - 1.6, by1 + 1.6, pcb_front - 1.5, zin + 0.1))  # end stop

    # ---- USB-C hole in the +X short wall, with a thinned pocket around it
    uw, uh = USB_HOLE
    cuts.append(cube(xi1 - 1, xo1 + 1, BOARD_Y - uw / 2, BOARD_Y + uw / 2,
                     port_z - uh / 2, port_z + uh / 2))
    # recess is cut from the outside so the plug's overmould can reach the port
    recess_out = cube(xo1 - (WALL - USB_THIN_WALL), xo1 + 1,
                      BOARD_Y - uw / 2 - 1.2, BOARD_Y + uw / 2 + 1.2,
                      port_z - uh / 2 - 1.2, port_z + uh / 2 + 1.2)
    cuts.append(recess_out)

    # ---- battery fence (low walls, the cell is held with double-sided tape)
    L, W, T = BATTERY
    room = (bx0 - 1.6 - 1.0) - (xi0 + 0.2)   # between the board end stop and the far wall
    if L + 2 * FIT > room and W + 2 * FIT <= room:
        L, W = W, L                            # turn the cell 90 degrees
    assert L + 2 * FIT <= room, (
        "battery (%.1f mm) does not fit beside this board (%.1f mm free); "
        "pick a smaller cell or a deeper CAVITY and stack them" % (min(L, W), room))
    ax1 = bx0 - 1.6 - 1.0 - 1.2
    ax0 = ax1 - L - 2 * FIT
    ay0, ay1 = -W / 2 - FIT, W / 2 + FIT
    fh = 2.0
    for seg in ((ax0 - 1.2, ax0, ay0 - 1.2, ay0 + 6), (ax0 - 1.2, ax0, ay1 - 6, ay1 + 1.2),
                (ax1, ax1 + 1.2, ay0 - 1.2, ay0 + 6), (ax1, ax1 + 1.2, ay1 - 6, ay1 + 1.2),
                (ax0 - 1.2, ax0 + 6, ay0 - 1.2, ay0), (ax1 - 6, ax1 + 1.2, ay0 - 1.2, ay0),
                (ax0 - 1.2, ax0 + 6, ay1, ay1 + 1.2), (ax1 - 6, ax1 + 1.2, ay1, ay1 + 1.2)):
        adds.append(cube(seg[0], seg[1], seg[2], seg[3], zin - fh, zin + 0.1))
    assert T + fh < CAVITY, "battery is thicker than the cavity"

    # ---- 6x6 tactile switch in the long wall
    s = BTN_SIDE
    y_wall_out = yo1 if s > 0 else yo0
    y_wall_in = yi1 if s > 0 else yi0
    bz = (KEEP_Z + zin) / 2 + 1.0       # middle of the new wall
    h = BTN_BODY / 2 + FIT / 2
    # thin the wall from the inside so the plunger sticks out further
    y_thin = y_wall_out - s * BTN_THIN_WALL
    cuts.append(cube(BTN_X - h, BTN_X + h, y_thin, y_wall_in - s * 0.01, bz - h, bz + h))
    # square plunger hole
    hs = BTN_STEM_HOLE / 2
    cuts.append(cube(BTN_X - hs, BTN_X + hs, y_wall_out + s * 1, y_thin - s * 0.5, bz - hs, bz + hs))
    # holder: two side cheeks, a floor on the back side, and a backing bar
    # behind the switch body. Open toward the display so the switch drops in.
    # The cheeks stand 4.0 mm off-centre so the legs (6.5 x 4.5 mm pattern)
    # clear them whichever way round the switch goes in; the plunger hole
    # does the actual locating.
    y_body_end = y_thin - s * BTN_BODY_H
    y_bar_end = y_body_end - s * 1.6
    ya, yb = sorted([y_wall_in, y_bar_end])
    ci = 4.0
    for xa, xb in ((BTN_X - ci - 1.4, BTN_X - ci), (BTN_X + ci, BTN_X + ci + 1.4)):
        adds.append(cube(xa, xb, ya, yb, bz - h, zin + 0.1))
    yfa, yfb = sorted([y_wall_in, y_body_end])
    adds.append(cube(BTN_X - ci - 1.4, BTN_X + ci + 1.4, yfa, yfb, bz + h, zin + 0.1))  # floor
    ya2, yb2 = sorted([y_body_end, y_bar_end])
    adds.append(cube(BTN_X - ci, BTN_X + ci, ya2, yb2, bz - 1.2, bz + 1.2))  # backing bar

    back = union([keep, shell] + adds)
    back = diff(back, cuts)
    info = dict(port_z=port_z, zb=zb, board=(bx0, bx1, by0, by1, pcb_front, pcb_back),
                battery=(ax0, ax1, ay0, ay1), button=(BTN_X, y_wall_out, bz))
    return back, info


def main():
    src, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    cap, body = load_parts(src)
    back, info = build(cap, body)
    print('back box: watertight', back.is_watertight, 'extents', back.extents.round(2),
          'volume', round(back.volume / 1000, 1), 'cm3')
    print('overall depth with cap:', round(info['zb'], 2), 'mm')
    print('USB-C centre', round(info['port_z'] - info['zb'], 2), 'mm from the back face')
    cap.export(os.path.join(out, 'asm_cap.stl'))
    back.export(os.path.join(out, 'asm_back.stl'))

    # print orientation: cap face down, box back down
    cap_p = cap.copy()
    cap_p.apply_translation(-cap_p.bounds[0] + [0, 0, 0])
    back_p = back.copy()
    back_p.apply_transform(trimesh.transformations.rotation_matrix(np.pi, [1, 0, 0]))
    back_p.apply_translation(-back_p.bounds[0] + [0, cap_p.extents[1] + 8, 0])
    cap_p.export(os.path.join(out, 'cap_front.stl'))
    back_p.export(os.path.join(out, 'back_box.stl'))
    scene = trimesh.Scene()
    scene.add_geometry(cap_p, node_name='cap_front', geom_name='cap_front')
    scene.add_geometry(back_p, node_name='back_box', geom_name='back_box')
    scene.export(os.path.join(out, 'case_parts.3mf'))
    return cap, back, info


if __name__ == '__main__':
    main()
