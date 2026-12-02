// VIA Clara v0.32 — two-half snap-fit case for Raspberry Pi Zero 2 W + Waveshare UPS HAT (C) with its
// 803040 battery + Raspberry Pi AI Camera (IMX500) + bone-conduction transducer.
//
// v0.32 (2026-12-01): the button head is 4.8 (was 5.0; it went in very tight and cannot be sanded), and a
// new part 09: a focus tool for the camera lens, a knurled knob with four 4 mm prongs (the one that ships
// with the camera does not reach the lens through the nose). test_focus_tool_thin has 8.2 prongs that pass
// the 8.4 lens hole.
//
// v0.31 (2026-12-01): more holes, almost no solid disc: a honeycomb of hexagonal holes (2.1 across flats,
// 0.7 webs) over the whole cover up to a 1.5 rim. The disc sits 1.5 above the cup rim, so the holes over
// the rim still breathe.
//
// v0.30 (2026-12-01): the earpiece cover gets a field of round holes (Ø 1.8 on a 2.8 hex grid, inside
// the cup's opening) in place of the single slot, so the sound gets out. Nothing else changes.
//
// v0.29 (2026-11-12): the v0.28 went the wrong way. The v0.27 arm was loose in the cup, not tight, and the
// v0.28's smaller plug was looser still ("too small"). The arm's cup plug is 6.0 square with 0.8 corners:
// 0.15 per side in the same printed socket (6.3, r 1.1). The cup does not change. test_cup_plug_* are the
// arm's end alone, at 5.8 / 6.0 / 6.2, to try in the printed cup before printing a whole arm.
//
// v0.28 (2026-11-11): the v0.27 cup's socket printed tight (its roof is a bridge in the print) and the arm did
// not go in. Only the arm changes: its cup plug is 5.1 square (was 5.6), 0.6 clear per side in the same socket.
//
// v0.27 (2026-11-10): the transducer cup is its own part (08), plugged onto the arm's end the way the arm plugs
// into the case, so the cable is threaded through a straight open tube. The cable channel is wider (Ø3.4, was
// Ø2.6: the tube wall is 1.0) and turns into the arm on a 3 mm radius inside the plug, with no square corner;
// the port through the case wall is Ø3.8 and flared on the inside.
//
// v0.26 (2026-11-09): the temple still met the arm. The elastic bridges go 3 more up (ELASTIC_Z 5.5) and the arm
// socket 1.5 more down (ARM_Z -5.5): 11 between the temple and arm axes, as far as the flat of the face allows.
//
// v0.25 (2026-11-09), from the v0.24 print: the mode button centred on the outer face; the Pi's mini HDMI and
// micro USB stand 2.0 past the board edge (0.8 modelled: the stack went in by force), so the cavity is 1.2
// taller on each side; the hex sockets 2 mm deeper; the glasses temple ran right over the bone arm: the
// elastic bridges go 2.5 up and the arm socket 3.5 down, and the transducer keeps its place against the temple;
// wider snap hooks with a taller bump.
//
// v0.24 (2026-11-05): the v0.23 with the microSD slot in the rear end 1 mm further in, toward the seam, and the
// front camera rib open along the whole bottom (connector) band, 7 mm up, in both halves (user).
//
// v0.23 (2026-11-05): the v0.22, chosen over the v0.21. The camera sits 2 mm further from the stack (10 mm from
// the board's back to the Pi and HAT), because the flex is coiled in that gap; the nose and the case grow 2 mm.
// The transducer cover (part 07) is 1.5 taller: the disc sits 1.5 above the cup rim and the fingers are 1.5
// longer, with the bead at the same place on the groove (the v0.22 print did not click on the arm).
//
// v0.22 (2026-11-01): the v0.20 with ONLY the camera turned, a quarter round in its own plane, so the picture
// comes out right as the case is worn (it came out turned 90 degrees, and the bus detector runs inside the
// sensor, so software cannot turn it). The FPC connector now faces down (-Z), toward the seam on the bottom
// face, and the 25 side runs across (Y); the camera guides follow it. The flex leaves downward, runs back
// along the floor and folds up into the Pi's CSI (the user routes it). Everything else is the v0.20's.
//
// v0.20, the version to print whole: the panel slide switch goes into the head-side wall. The window is 4.2
// wide (was 5.2) and 2 mm lower, so a ~20 mm flange clears the chamber's top corner, and two Ø2.3 pins
// 14.8 apart, 2 mm tall, hold the switch's flange through its screw holes (found with the test_panel_switch
// prints); glue fixes it. The printed slider (part 05) is gone. Curves at 128 segments instead of 64.
//
// v0.19: the panel switch test again, now a single window: of the v0.18 pitches the 14.0 one
// was closest but needs 0.5 more (14.5); pins twice as thick (Ø3) and 2 mm tall.
//
// v0.18: a panel slide switch glued in the head-side wall replaces the HAT switch and the
// printed slider; test_panel_switch finds the pin spacing first.
//
// v0.17: the transducer cup 2 mm wider (Ø17); the Ø14 transducer did not go into the Ø15 one.
//
// v0.16, after printing the v0.15 (almost right): hex sockets 2 mm deeper (3.5), the halves did not close.
//
// v0.15, the user's review of the v0.14: hollow hex sockets (5.0 AF) again instead of pins; a solid
// transducer cover with one slot toward the ear; the slider knob 1 mm prouder, a square pocket on the
// lever and longer pocket walls; the button a plain cylinder 2 mm longer.
//
// v0.14, after the v0.13 test prints (camera right): a Ø1.8 pin into the hole of each hex above the Pi
// instead of a socket; a round cup for the round transducer (Ø15 x 6) with a snap-on grille (part 07);
// no button lid (the button holds in its pocket).
//
// v0.13, after the v0.12 test prints: camera slot 0.2 wider, the camera 1 mm forward so the flex is not
// forced, the front rib open at the corner where a small part sits, and a hex-socket size test.
//
// v0.12, after printing the v0.11 (see README.md): 5.0 from the front camera rib to the front wall, so
// the lens fits (it was 2.65).
//
// v0.11, after printing the v0.10: the power-switch window sized to the switch itself; a
// camera slot without fine features (1.2 ribs, no crush ribs); the mode button moved off the Pi's heatsink;
// the microSD space mirrored to the real slot and open at the rear end; a bone-arm joint that fits; a
// shorter nose and a hollow rear end.
//
// v0.10, after the first print of the v0.9:
//   - the brass hex standoffs stand above the Pi (same side as the header) and only Phillips screw heads
//     sit under the HAT: the hexes drop into loose sockets in the RIGHT half and the left wall rests on
//     the screw heads, so the stack comes out without tools (no heat-staking for now);
//   - real room for the microSD card at the rear (the v0.9 print had to be cut);
//   - thinner walls (1.6 on the sides, 2.7 top and bottom where the snap beams live) and a cavity that
//     follows the stack: 28.45 x 37.2 instead of 31.4 x 37.6;
//   - camera turned 90 degrees in its plane so the picture matches the wearer's view: the FPC connector
//     sits on the +Y edge (Pi side) and the flex runs straight to the CSI without a twist;
//   - room in front of the PCB for the camera's square lens holder, and a bottom twin for the front snap
//     now that the flex no longer lies on the chamber floor; a wider power slider knob.
//
// Units: mm. Frame: X along the temple (front = -X, camera end), Y across (left half / head side
// is Y < 0, right half / outer side is Y > 0, parting plane Y = 0), Z up.
// Sources: Raspberry Pi Zero 2 W mechanical drawing, AI Camera product brief (Sept. 2024, page 4),
// Waveshare UPS HAT (C) wiki photos, and the v0.9 test print. Values tagged MEASURE must be checked
// with a caliper.

$fn = $preview ? 40 : 128;     // v0.20: 64 left visible facets on the round parts
PART = is_undef(PART) ? "assembly" : PART;
SHOW_HW = is_undef(SHOW_HW) ? true : SHOW_HW;
EXPLODE = is_undef(EXPLODE) ? 0 : EXPLODE;
// Two versions of the same case:
//   "integrated": the camera sits inside the two halves (two-piece body);
//   "cap": the nose is a separate camera cap (three-piece body). The camera board sits on four posts
//   through its mounting holes, and a ring on the back of the cap goes into the body, where the two
//   halves trap its bead when they close: no screws, no clips to break.
VARIANT = is_undef(VARIANT) ? "integrated" : VARIANT;
CAP = VARIANT == "cap";

// ---------- Board stack (X: front -> rear) ----------
PI_L = 65;
PI_W = 30;
PI_CX = 3.0;
STACK_FRONT_X = PI_CX - PI_L / 2;    // -29.5: Pi CSI connector + HAT switch end
STACK_REAR_X = PI_CX + PI_L / 2;     //  35.5: Pi microSD + HAT micro USB end
PI_HOLE_X = 29.0;                    // 58 x 23 hole pattern, shared by the Pi and the HAT
PI_HOLE_Z = 11.5;

// Under the HAT only the Phillips screw heads stick out.
SCREW_HEAD_D = 4.5;              // MEASURE
SCREW_HEAD_H = 1.8;              // MEASURE
UNDER_CLEAR = 0.05;              // the left wall rests on the screw heads: with the hex sockets, that holds the stack

// Above the Pi the hexes stand only 1.2 (measured): too little to heat-stake without heating the board.
// The stack is held by the closed case instead: posts on the right half locate it on those hexes, and
// the left wall rests on the screw heads under the HAT.
HEX_AF = 4.8;                    // the 5.0 socket of test_hex_sizes fits it (2026-10-26)
HEX_H = 1.2;                     // measured: how far it stands above the Pi's top face
HEX_HOLE_D = 2.2;                // measured: the hole in the top of each hex (the first "2.2" was this)
// Hollow hex sockets like socket 5 of test_hex_sizes (user, 2026-10-26). The right half prints outer face
// down, so the sockets open upward and need no support inside. A post that wraps a 5 mm hex is ~8 mm
// across: it is cut back where it would reach the GPIO header or the ports (pi_tall_parts).
HEX_ENGAGE = 1.0;                // how much of the hex goes into the socket
SOCKET_AF = 5.0;
SOCKET_DEPTH = HEX_ENGAGE + 0.5 + 4.0;   // v0.15 print: 1.5 lifted the stack; v0.24 print: 2 more, the hexes bottomed out
PAD_D = SOCKET_AF * 2 / sqrt(3) + 2.4;   // 8.2: 1.2 of wall at the socket corners

// Stack heights along Y (head side -> outer side)
HAT_PCB = 1.6;
HAT_UNDER = 0.9;                 // tallest part under the HAT (Waveshare STEP model)
BAT = [40, 30, 8];               // 803040, on the pogo-pin side of the HAT
HEADER_TAIL = 3.0;               // solder tails of the male header under the Pi
BOARD_GAP = BAT[2] + HEADER_TAIL + 0.3;   // HAT top face to Pi bottom face (11.3; fitted in the v0.9 print)
PI_PCB = 1.4;
PI_PARTS = 3.2;                  // tall connectors on the Pi top side (mini HDMI, micro USB)
PI_PARTS_LOW = 1.6;              // MEASURE: everything else on the Pi top (the RP3A0 chip, passives)
HEADER_H = 8.5;                  // male header above the Pi PCB (2.5 plastic + 6 pin)
HEADER_CLEAR = 0.6;
HEADER_Z = [9.0, 14.0];          // header band: top long edge (pin 1 at the microSD end)
// mini HDMI and the two micro USB on the bottom long edge (official drawing: centres 12.4 / 41.4 / 54
// from the microSD end), on the top side; they stand past the PCB edge
PI_PORTS = [[12.4, 11.2], [41.4, 8.0], [54.0, 8.0]];   // [centre from the microSD end, width]
PI_PORT_OVERHANG = 2.0;          // v0.24 print: the connectors stand 2 mm past the board edge (0.8 was a guess)
// Heatsink on the RP3A0 (kept): 12 x 12 x 4, on the chip in the middle of the board. Its position is read
// off the official drawing: centre ~25 from the microSD end, ~16.7 from the header edge.
HEATSINK = [12, 12, 4];          // measured: X x Z x height above the Pi top
HEATSINK_C = [25, 16.7];         // MEASURE: centre, from the microSD end / from the header edge

// ---------- Cavity and walls: the stack sets the width ----------
WALL = 1.6;                      // side walls
WALL_TB = 2.7;                   // top and bottom walls: they hold the snap beams (>= 1.0 of skin over them)
UNDER_HAT = max(SCREW_HEAD_H, HAT_UNDER) + UNDER_CLEAR;
ABOVE_PI = max(HEADER_H, HEX_H, HEATSINK[2]) + HEADER_CLEAR;
CAV_HY = (UNDER_HAT + HAT_PCB + BOARD_GAP + PI_PCB + ABOVE_PI) / 2;   // 12.625
CAV_HZ = PI_W / 2 + PI_PORT_OVERHANG + 0.2;   // 17.2: 30 mm boards + the port overhang + 0.2
CAV_L = 67.2;
LEFT_FACE = -(CAV_HY + WALL);    // head side
RIGHT_FACE = CAV_HY + WALL;      // outer side
OUT_W = 2 * (CAV_HY + WALL);     // 28.45
OUT_H = 2 * (CAV_HZ + WALL_TB);  // 37.2

HAT_BOTTOM_Y = -CAV_HY + UNDER_HAT;
HAT_TOP_Y = HAT_BOTTOM_Y + HAT_PCB;
PI_BOTTOM_Y = HAT_TOP_Y + BOARD_GAP;
PI_TOP_Y = PI_BOTTOM_Y + PI_PCB;
HEADER_TOP_Y = PI_TOP_Y + HEADER_H;
HEX_TIP_Y = PI_TOP_Y + HEX_H;
PAD_MOUTH_Y = HEX_TIP_Y - HEX_ENGAGE;                   // socket mouth, 0.2 above the Pi

// UPS HAT (C) parts in the HAT frame, scaled from the Waveshare photo: x from the switch end;
// case z = (distance from the edge opposite the pogo pins) - 15.
BAT_X0 = 6.5;                    // clear of the standoffs at x = 3.5
SW_BODY_X = [-0.3, 5.7];         // slide switch housing, overhangs the board edge
SW_BODY_Z = [-6.65, 6.65];
SW_BODY_H = 7.0;                 // MEASURE: housing height above the HAT
LEVER_TIP = 4.4;                 // lever reaches 4.4 past the board edge
LEVER_W = 2.9;                   // along Z (the travel axis)
LEVER_Y = [2.0, 5.0];            // MEASURE: lever above the HAT top face
LEVER_TRAVEL = 3.3;              // MEASURE: ON at -Z, OFF at +Z
USB_X = [59.6, 65.3];            // charging micro USB, faces the rear
USB_Z = [-6.8, 1.0];
USB_H = 3.0;
JST_X = [51.5, 58.0];
JST_Z = [-15.2, -10.1];
JST_H = 6.0;

// ---------- Raspberry Pi AI Camera (product brief, Sept. 2024, page 4) ----------
// v0.22: the picture is upright when the edge opposite the connector is up, so the connector faces down
// (-Z): the 25 side runs along Y, the 23.862 side (the connector at its lower end) along Z. Up to v0.21 the
// connector faced +Y and the picture came out turned 90 degrees when worn.
AI_CAM_W = 25.0;                 // along Y
AI_CAM_H = 23.862;               // along Z; FPC connector on the -Z edge
AI_CAM_PCB_T = 1.12;
AI_CAM_LENS_FROM_TOP = 14.4;     // from the edge opposite the connector; centred across the 25 side
AI_CAM_LENS_FROM_TOP_C = AI_CAM_H - AI_CAM_LENS_FROM_TOP;   // the same, from the connector edge (9.46)
AI_CAM_BARREL_D = 8.0;           // measured: the lens, 1 mm tall, on top of the square holder
AI_CAM_BARREL_REACH = 4.0;       // measured: holder 3 + lens 1, from the PCB front
// The square lens holder between the PCB and the barrel. The v0.9 print showed the drawing's numbers
// fall short (the holder did not fit), so the defaults carry margin.
AI_CAM_HOLDER = [11.0, 3.0];     // measured: side of the square holder, and how far it stands off the PCB front
AI_CAM_CONN_W = 19.61;           // along Y
AI_CAM_CONN_H = 5.71;            // along Z, from the connector edge
AI_CAM_CONN_REACH = 3.8;

CHAMBER_HZ0 = 13.4;              // integrated chamber; the power slider is sized from it in both versions
CAM_Y0 = 0;                      // board centre in Y: the 25 side fits the v0.20 chamber (12.93): 0.3 of slot clearance, 0.13 to spare
// the connector edge 1.4 above the chamber floor, the room the v0.20 left past it for the flex
CAM_EDGE_Z = -CHAMBER_HZ0 + 1.4;
CAM_Z0 = CAM_EDGE_Z + AI_CAM_H / 2;                  // board centre in Z
LENS_Y = CAM_Y0;
LENS_Z = CAM_EDGE_Z + AI_CAM_LENS_FROM_TOP_C;

// The camera sits as close to the Pi as the flex allows: its connector ends 4.2 mm before the Pi edge,
// room for the flex to step down to the CSI. The nose follows from the front rib (CAM_GUIDE_TO_FRONT).
CAM_BACK_X = -39.5;              // v0.12 test: 1 mm forward, the flex was forced; v0.23: 2 more, the flex is coiled there
CAM_FRONT_X = CAM_BACK_X - AI_CAM_PCB_T;
LENS_RECESS = 0.6;               // depth of the chamfer on the outside of the lens hole
CAM_CONN_BACK_X = CAM_BACK_X + AI_CAM_CONN_REACH;
// the board slides in along Y, so the hole must pass the Ø8 lens across the parting plane (LENS_Y off it;
// on it since v0.22, so the hole is the lens plus 0.4)
LENS_HOLE_D = 2 * sqrt(pow(AI_CAM_BARREL_D / 2, 2) + pow(LENS_Y, 2)) + 0.4;   // 8.4

CHAMBER_HY = 12.931;             // as the v0.20 (so the walls, the switch and the faces stay the same)
CHAMBER_HZ = CAP ? 14.2 : CHAMBER_HZ0;  // the cap version needs room above and below the board for its ring
CHAMBER_R = 1.5;
// No fine features: the v0.10 print could not reproduce 0.65 ribs and 0.6 crush ribs.
RIB_T = 1.2;                     // three extrusion lines
RIB_GAP = 0.25;                  // board thickness clearance, each side (v0.12 test: 0.15 was too tight)
RIB_OVERLAP = 1.0;               // how far the ribs cover the PCB edge
EDGE_CLEAR = 0.3;                // slot clearance around the board edges
CAM_CORNER_FREE = [7.0, 3.5];    // front rib left open: from the connector edge (Z, up), from the +Y edge (Y, in)
// The v0.11 print: with 2.65 from the front rib's centre to the inside of the front wall, the lens did
// not fit. The user measured what it needs: 5.0.
CAM_GUIDE_TO_FRONT = 5.0;
CHAMBER_FRONT_X = CAM_FRONT_X - RIB_GAP - RIB_T / 2 - CAM_GUIDE_TO_FRONT;
NOSE_WALL = 1.2;                 // the front wall, with the lens hole through it
NOSE_X = CHAMBER_FRONT_X - NOSE_WALL;    // -44.6 (v0.11 print: -42.2)

// ---------- Snap fit: in-plane beams with a hook across the parting plane ----------
// The beam lies along X inside the right-half wall and flexes in Z, so on the print bed (outer
// face down) it bends within the layers, not across them. [hook centre X, hook width, cavity
// half height, side of the root (+1 = root at larger X), beam length, walls (2 = top and bottom)]
// v0.11 print: the front pair sat over the camera ribs, fused to them, so the beam could not flex and
// broke. The hook now sits behind the ribs, where nothing is under it, and the beam runs forward over
// the ribs with a gap under it (snap_reliefs).
// v0.25 (user: sturdier): the body hooks 7 wide (were 5) and the rear ones 5 (were 4), with the free ends where
// they were; the bump 0.5 (was 0.4)
SNAPS_ALL = [[-33.0, 3.0, CHAMBER_HZ, -1, 5.0, 2], [-13.0, 7.0, CAV_HZ, -1, 10.0, 2], [17.0, 7.0, CAV_HZ, -1, 10.0, 2],
             [29.5, 5.0, CAV_HZ, -1, 5.0, 2]];   // the rear pair replaces the old pins, which broke
// With a camera cap the front pair would land in the cap, and the cap's strips only hold it in X, not
// the halves together. So that version turns the x -12 pair round, root to the rear, which brings its
// hooks forward to x -22, about 11 mm behind the joint.
SNAPS = CAP ? [[-22.0, 5.0, CAV_HZ, 1, 10.0, 2], for (t = SNAPS_ALL) if (t[0] > 0) t] : SNAPS_ALL;
SNAP_T = 1.2;                    // beam / hook thickness (Z)
SNAP_DEPTH = 2.5;                // beam depth inside the right half (Y)
SNAP_GAP = 0.45;                 // relief above the beam and at its free end
SNAP_BACK_GAP = 0.7;             // relief behind the beam: room for bridge sag so it does not fuse to the wall
SNAP_UNDER_GAP = 0.6;            // room under a nose beam: the hook bump is 0.5
SNAP_WEB = 0.4;                  // breakaway web across the end slot: the beam prints as a bridge; cut it after printing
HOOK_LEN = 3.0;                  // hook reach past the parting plane
BUMP_H = 0.5;
SNAP_CLEAR = 0.05;               // recess roof over the hook: engagement = BUMP_H - SNAP_CLEAR
LIP_T = 1.2;
LIP_CLEAR = 0.2;
LIP_LEN = 2.5;
LIP_SEGMENTS = [[-30.5, -25.0, CAV_HZ], [-8.2, 5.0, CAV_HZ]];
PIN_D = 2.4;
PIN_LEN = 2.6;
PIN_HOLE_D = 2.75;
PINS = [];                       // the rear end is a hollow shell now: the lips align the halves

// ---------- Mode button (one) ----------
BUTTON_X = -3.2;                 // v0.25: centred on the outer face (its ends are at -47.8 and 41.4), clear of the heatsink
BUTTON_Z = 0.0;
BUTTON_WALL = 1.4;
BUTTON_HOLE_D = 5.4;
BUTTON_HEAD_D = 4.8;             // v0.32: 5.0 went in very tight
BUTTON_PROUD = 2.8;              // v0.14: 2 mm longer
BUTTON_FLANGE_T = 0.6;
// 4 x 4 x 1 SMD tact switch (measured); its actuator is under 1 mm, so the printed cap is glued onto it.
// The cap and then the switch go into a pocket open toward the inside of the right half; a printed lid
// (part 06) presses into a step behind the switch and holds it when the button is pushed from outside.
SWITCH_W = 4.0;                  // body, square (measured)
SWITCH_BODY_T = 1.0;             // measured
SWITCH_T = 1.5;                  // MEASURE: body + actuator ("under a millimetre" on top of the body)
SWITCH_ACT_D = 2.0;
SWITCH_LEG_SPAN = 5.8;           // MEASURE: the SMD legs across X
SW_TOP_Y = RIGHT_FACE - BUTTON_WALL - BUTTON_FLANGE_T;     // flange face = actuator tip (glued)
SW_BASE_Y = SW_TOP_Y - SWITCH_T;
POCKET = [6.4, 6.4];             // takes the cap's flange and the switch with its legs
BUTTON_FLANGE = [5.6, 5.6];
LID_T = 1.2;
LID = [POCKET[0] + 1.0, POCKET[1] + 1.0];                 // the lid sits in a step 0.5 wider than the pocket
WIRE_GAP = 1.0;                  // room under the switch for the wires soldered to its legs
LID_BOSS = 3.0;                  // the lid backs the switch body through a boss, clear of the legs
LID_Y = SW_BASE_Y - WIRE_GAP;    // top face of the lid plate (the step)
SLEEVE_T = 1.2;

// ---------- Rear ----------
// The microSD goes in and out through a slot in the rear end (the card end sits ~2 inside: tweezers). The v0.9 print had
// to be cut there, so the rear now leaves the card real room past the Pi edge.
SD_ZC = 1.9;                     // card centre, ~13.1 from the header edge (mirrored from v0.10, which had it on the wrong side)
SD_CARD_OUT = 3.5;               // MEASURE: how far the card sticks out past the Pi edge
SD_CLEAR = 1.0;
SD_SLOT_SHIFT = 1.0;             // v0.24 (user): the rear slot 1 mm toward the seam (-Y)
CHARGE_PLUG = [11.5, 7.5];       // moulded micro USB plug: Z x Y
CHARGE_CLEAR = 0.5;              // per side: holes print undersize

// ---------- Power slider (HAT switch, head-side face) ----------
// One solid with a common X range, so it prints lying flat on its -X face. With the camera flex now on
// the Pi side, the slider takes the whole space behind the camera: a 9 mm wide knob.
// The window and the knob match the lever itself: its exposed part (x -33.9 .. -29.8) and its travel.
SLIDER_X = [hat_x(-LEVER_TIP) + 0.1, hat_x(SW_BODY_X[0]) - 0.2];   // -33.8 .. -30.0
SLIDER_PLATE_X1 = -28.6;         // the plate runs on past the window, short of the HAT screw heads
SLIDER_KNOB_Z = 3.0;
SLIDER_KNOB_PROUD = 2.5;         // v0.14: 1 mm more, easier to find from outside
SLIDER_PLATE_T = 1.0;
SLIDER_PRONG_T = 1.2;
SLIDER_CLEAR = 0.35;
SLIDER_FIT = 0.1;                // the square pocket around the lever, each side
SLIDER_PRONG_EXTRA = 1.0;        // v0.14: the walls of the pocket reach 1 mm further past the lever
SLIDER_WIN_SIDE = 0.7;           // window past the knob in X, each side (window 5.2 wide)
SLIDER_S = LEVER_TRAVEL / 2;                         // knob stroke each way: the pocket follows the lever
SLIDER_WIN_Z = SLIDER_KNOB_Z + LEVER_TRAVEL + 2 * SLIDER_CLEAR + 0.4;   // the window size that worked (7.4)
SLIDER_TOP = CHAMBER_HZ0 - CHAMBER_R - 0.1;          // where the chamber wall starts to round off (same slider for both versions)
SLIDER_P1 = SLIDER_TOP - SLIDER_S;                   // plate top, slider-local
SLIDER_W1 = SLIDER_P1 - SLIDER_S - 0.8;              // window top: the plate overlaps it by 0.8 at ON
SLIDER_W0 = SLIDER_W1 - SLIDER_WIN_Z;
SLIDER_P0 = SLIDER_W0 - SLIDER_S - 0.8;              // plate bottom: overlaps by 0.8 at OFF
SLIDER_KNOB_C = (SLIDER_W0 + SLIDER_W1) / 2;

// ---------- Elastic channel, bone arm ----------
ELASTIC_XS = [-19.5, 12.5];
ELASTIC_Z = 5.5;                 // v0.25: 2.5, the temple rode right over the arm; v0.26: 5.5 (bridges reach z 13.5, the flat ends at 13.7)
ARM_Z = -5.5;                    // arm socket centre (v0.24 -0.5, v0.25 -4.0): the boss reaches z -13.2
TRANSDUCER_CENTER_Z0 = -16.0 + ELASTIC_Z;   // the transducer keeps its place against the temple
ARM_DROP = TRANSDUCER_CENTER_Z0 + 1.1 - ARM_Z;   // arm end 1.1 above the transducer axis, as in the v0.24
ELASTIC_W = 7.0;
ELASTIC_GAP = 2.5;               // bridges reach the same plane as the arm boss (3.8 proud)
ELASTIC_BRIDGE_T = 1.6;
ELASTIC_LEN = 12.0;

ARM_DY = LEFT_FACE + 12.1;       // the arm socket follows the head-side face (v0.8 had it at -12.1)
// Round transducer (measured 2026-10-26: Ø 14 x 5) in a round cup that opens toward the head, closed
// by a snap-on grille (part 07). The cup's axis is Y; its open face is at CUP_FACE_Y.
TRANSDUCER_D = 14.0;
TRANSDUCER_H = 5.0;
CUP_D = 17.0;                    // v0.16 print: a 15 cup did not take the Ø14 transducer; 2 mm more to test
CUP_DEPTH = 6.0;                 // user: 5.5 to 6 for a 5 mm transducer
CUP_WALL = 2.2;
CUP_OUTER_D = CUP_D + 2 * CUP_WALL;
CUP_LEN = 8.8;                   // along Y: depth + floor
TRANSDUCER_CENTER = [69.0, -22.0 + ARM_DY - 1.0, TRANSDUCER_CENTER_Z0];   // keeps its place against the temple
CUP_FACE_Y = TRANSDUCER_CENTER[1] - CUP_LEN / 2;
// grille snap: a skirt of fingers over the cup rim, with a bead that drops into a groove on the cup
GRILLE_T = 1.2;
GRILLE_SKIRT_T = 0.8;
GRILLE_SKIRT_L = 3.1;            // from the rim along the cup; ends inside the groove band
GRILLE_CLEAR = 0.2;
GRILLE_RAISE = 1.5;              // v0.22 print: the cover did not click; the disc sits this far above the rim and the
                                 // fingers are as much longer (user: 1 to 2 mm taller)
GRILLE_BEAD = 0.3;               // bead height; the groove is 0.45 deep
GRILLE_GROOVE_Y = [2.2, 3.2];    // groove band, from the rim
GRILLE_GAP_ANGLE = 70;           // no skirt where the arm tube joins the cup (the -X side)
// v0.30: the cover is a field of holes (was one 1.6 x 8 slot), so the sound gets out.
// v0.31: a honeycomb over almost the whole disc (user: "almost no border")
GRILLE_HOLE_FLAT = 2.1;          // hexagonal holes, across flats
GRILLE_HOLE_PITCH = 2.8;         // 0.7 webs between holes
GRILLE_HOLE_R = 9.0;             // hole centres up to here: a solid rim of about 1.5 is left for the skirt
GRILLE_HOLES = [for (j = [-5 : 5]) for (i = [-5 : 5])
    let(p = [GRILLE_HOLE_PITCH * (i + (j % 2 == 0 ? 0 : 0.5)), GRILLE_HOLE_PITCH * sqrt(3) / 2 * j])
    if (norm(p) <= GRILLE_HOLE_R) p];

// Outer shape: X, total Y width, total Z height, corner radius. Flat sides between -47 and 30.
NOSE_H = 2 * (CHAMBER_HZ + WALL_TB);   // 32.2 (33.8 with the camera cap): the chamber plus the walls that hold the front snaps
stations = [
    [NOSE_X, OUT_W - 1.2, NOSE_H - 1.6, 4.6],
    [NOSE_X + 2.7, OUT_W, NOSE_H, 5.0],
    [-37.0, OUT_W, NOSE_H, 5.2],
    [-31.0, OUT_W, OUT_H - 0.4, 6.0],
    [-24.0, OUT_W, OUT_H, 6.2],
    [ 30.0, OUT_W, OUT_H, 6.2],
    [ 35.0, OUT_W - 0.2, OUT_H, 6.0],          // full height over the rear snaps
    [ 37.6, OUT_W - 0.8, OUT_H - 2.4, 5.8],
    [ 39.6, OUT_W - 2.8, OUT_H - 7.0, 5.4],
    [ 41.2, OUT_W - 6.8, OUT_H - 12.6, 4.8]
];
// The shell is hollow end to end: the same stations shrunk by the walls (1.6 at the sides, 2.4 top and
// bottom) up to 1.6 before the rear face. In the middle this is exactly the cavity;
// at the rear it empties what used to be a solid block.
inner_stations = [for (st = stations) if (st[0] >= CHAMBER_FRONT_X - 0.01 && st[0] <= 39.6)
                     [st[0], st[1] - 2 * WALL, st[2] - 2 * WALL_TB, max(st[3] - WALL, 1.0)]];

// ---------- Helpers ----------
module rr2d(s = [10, 10], r = 2) { offset(r = r) square([max(.2, s[0] - 2 * r), max(.2, s[1] - 2 * r)], center = true); }
module rounded_box3d(size = [10, 10, 10], r = 1.5) {
    minkowski() {
        cube([max(.2, size[0] - 2 * r), max(.2, size[1] - 2 * r), max(.2, size[2] - 2 * r)], center = true);
        sphere(r = r, $fn = 24);
    }
}
module rounded_prism_x(L, W, H, r = 2) { translate([-L / 2, 0, 0]) rotate([0, 90, 0]) linear_extrude(height = L) rr2d([H, W], r); }
module slice_x(x, w, h, r, t = .30) { translate([x, 0, 0]) rotate([0, 90, 0]) linear_extrude(height = t, center = true) rr2d([h, w], r); }
module capsule(p1, p2, r = 2) { hull() { translate(p1) sphere(r = r, $fn = 28); translate(p2) sphere(r = r, $fn = 28); } }
module loft(st) { for (i = [0 : len(st) - 2]) hull() { slice_x(st[i][0], st[i][1], st[i][2], st[i][3]); slice_x(st[i + 1][0], st[i + 1][1], st[i + 1][2], st[i + 1][3]); } }
module box(p0, p1) { translate([min(p0[0], p1[0]), min(p0[1], p1[1]), min(p0[2], p1[2])]) cube([abs(p1[0] - p0[0]), abs(p1[1] - p0[1]), abs(p1[2] - p0[2])]); }
module hex_y(af, h) { rotate([-90, 0, 0]) rotate([0, 0, 30]) cylinder(h = h, r = af / sqrt(3), $fn = 6); }
module half_space(side) { translate([0, side * 100, 0]) cube([200, 200, 200], center = true); }
module both_walls(n = 2) { children(); if (n > 1) mirror([0, 0, 1]) children(); }
function hat_x(x) = STACK_FRONT_X + x;

// ---------- Shell ----------
module outer_shell() { loft(stations); }

// grow: the camera ribs are cut with a slightly larger chamber, so they overlap the walls and fuse with them
module chamber(grow = 0) {
    translate([(CHAMBER_FRONT_X + STACK_FRONT_X + 1) / 2, 0, 0])
        rounded_prism_x(STACK_FRONT_X + 1 - CHAMBER_FRONT_X, 2 * (CHAMBER_HY + grow), 2 * (CHAMBER_HZ + grow), CHAMBER_R + grow);
}
module cavity() {
    translate([PI_CX, 0, 0]) rounded_prism_x(CAV_L, 2 * CAV_HY, 2 * CAV_HZ, 2.5);
    chamber();
    // the hollow shell from the Pi back (in the nose the chamber already is the hollow)
    intersection() { loft(inner_stations); box([STACK_FRONT_X, -50, -50], [50, 50, 50]); }
    // microSD: room past the Pi's rear edge for the card at the Pi level
    box([STACK_REAR_X - 1, PI_BOTTOM_Y - 0.3, SD_ZC - 7.5], [STACK_REAR_X + SD_CARD_OUT + SD_CLEAR, PI_TOP_Y + 3.0, SD_ZC + 7.5]);
}

module lens_opening() {
    translate([NOSE_X - 2, LENS_Y, LENS_Z]) rotate([0, 90, 0]) cylinder(h = CHAMBER_FRONT_X - NOSE_X + 2.1, d = LENS_HOLE_D);
    // chamfer: the 66 x 52 degree field of view clears the face
    translate([NOSE_X - 0.01, LENS_Y, LENS_Z]) rotate([0, 90, 0]) cylinder(h = LENS_RECESS + 0.02, d1 = LENS_HOLE_D + 2 * LENS_RECESS * 1.2, d2 = LENS_HOLE_D);
}

module rear_openings() {
    // microSD: the card's space opens through the rear end, so the card goes in and out with the case closed
    box([STACK_REAR_X, PI_TOP_Y - 0.6 - SD_SLOT_SHIFT, SD_ZC - 6.5], [50, PI_TOP_Y + 2.4 - SD_SLOT_SHIFT, SD_ZC + 6.5]);
    // charging micro USB of the HAT: straight channel for the moulded plug
    translate([STACK_REAR_X + 5, HAT_TOP_Y + USB_H / 2, (USB_Z[0] + USB_Z[1]) / 2]) rounded_box3d([12, CHARGE_PLUG[1] + 2 * CHARGE_CLEAR, CHARGE_PLUG[0] + 2 * CHARGE_CLEAR], 1.5);
}

// ---------- Camera slot: ribs in front of and behind the PCB, stops on its four edges ----------
module camera_frame() {
    front0 = CAM_FRONT_X - RIB_GAP - RIB_T;
    back1 = CAM_BACK_X + RIB_GAP + RIB_T;
    hy = AI_CAM_W / 2;           // v0.22: the 25 side across (Y), the 23.862 side up (Z)
    hz = AI_CAM_H / 2;
    intersection() {
        chamber(0.2);
        difference() {
            box([front0, -50, -50], [back1, 50, 50]);
            // the board itself, with clearance on the thickness and on the four edges
            box([CAM_FRONT_X - RIB_GAP, CAM_Y0 - hy - EDGE_CLEAR, CAM_Z0 - hz - EDGE_CLEAR],
                [CAM_BACK_X + RIB_GAP, CAM_Y0 + hy + EDGE_CLEAR, CAM_Z0 + hz + EDGE_CLEAR]);
            // open window: optics in front, parts behind
            box([front0 - 1, CAM_Y0 - hy + RIB_OVERLAP, CAM_Z0 - hz + RIB_OVERLAP], [back1 + 1, CAM_Y0 + hy - RIB_OVERLAP, CAM_Z0 + hz - RIB_OVERLAP]);
            // the FPC connector and the flex leave the back of the board at the bottom (-Z) edge
            box([CAM_BACK_X, CAM_Y0 - AI_CAM_CONN_W / 2 - 0.6, -50], [back1 + 1, CAM_Y0 + AI_CAM_CONN_W / 2 + 0.6, CAM_EDGE_Z + AI_CAM_CONN_H + 0.5]);
            // v0.12 test: a small part on the lens side, in the corner of the connector edge and the edge that
            // now faces +Y, hit the front rib. Turned, that part leads as the board slides in (along +Y, into the
            // right half), so the rib is open over that band all the way from the split (v0.22 review)
            // v0.24 (user): the bottom band is open across the whole width, in both halves
            box([front0 - 1, -50, -50], [CAM_FRONT_X, 50, CAM_EDGE_Z + CAM_CORNER_FREE[0]]);
        }
    }
}

// v0.22: the camera flex leaves the connector downward, runs back along the floor of the chamber, and rises
// in front of the Pi to fold into the CSI (Pi top side, front edge). Nothing of the case may enter this
// volume; the HAT's own old switch, in front of the HAT, is left out of it (the user routes the flex).
module flex_keepout() {
    fw = AI_CAM_CONN_W / 2 - 1;
    // the floor run and the rise stop short of the front hex post, which stands 0.6 past the Pi's edge
    rise_x1 = min(hat_x(SW_BODY_X[0]), PI_CX - PI_HOLE_X - PAD_D / 2) - 0.2;
    box([CAM_BACK_X + 0.2, CAM_Y0 - fw, -CHAMBER_HZ + 0.1], [rise_x1, CAM_Y0 + fw, CAM_EDGE_Z]);
    box([CAM_CONN_BACK_X, CAM_Y0 - fw, -CHAMBER_HZ + 0.1], [rise_x1, CAM_Y0 + fw, fw]);
    box([CAM_CONN_BACK_X, PI_TOP_Y - 0.5, -fw], [STACK_FRONT_X, CAM_Y0 + fw, fw]);
}

// ---------- Pads (right half): the hex standoffs above the Pi seat here ----------
module pad_solid() { translate([0, PAD_MOUTH_Y, 0]) rotate([-90, 0, 0]) cylinder(h = CAV_HY + 0.5 - PAD_MOUTH_Y, d = PAD_D, $fn = 48); }
// the four posts, cut back 0.3 from the header and the ports (in the model frame)
module pads() { difference() { pad_positions() pad_solid(); pi_tall_parts(0.3); } }
// a flat faces the header and the ports, where the post is cut back: 0.8 of wall there
// (turn the standoffs to match when fitting the stack)
module pad_socket() { translate([0, PAD_MOUTH_Y - 0.01, 0]) hex_y(SOCKET_AF, SOCKET_DEPTH); }
module pad_positions() { for (dx = [-PI_HOLE_X, PI_HOLE_X], z = [-PI_HOLE_Z, PI_HOLE_Z]) translate([PI_CX + dx, 0, z]) children(); }

// ---------- Power slider: a knob on the head-side face drives the HAT switch lever ----------
// v0.20: a panel slide switch, wired to the HAT, replaces the printed slider. Its knob comes out of the window
// the slider had (same length, 1 mm narrower) and its flange sits on the inner face of the wall, its two screw
// holes on the pins; glue holds it. Centred 2 mm lower than the slider window: a flange ~20 long centred there
// would reach the rounded top corner of the chamber.
PANEL_SW_DROP = 2.0;
PANEL_SW_C = [(SLIDER_X[0] + SLIDER_X[1]) / 2, SLIDER_KNOB_C - PANEL_SW_DROP];    // window centre: x, z
// a raised dot below the window marks the bottom end of the stroke
module slider_on_dot() {
    translate([PANEL_SW_C[0], LEFT_FACE + 0.3, PANEL_SW_C[1] - PANEL_SW_WIN[1] / 2 - 1.6]) rotate([90, 0, 0]) cylinder(h = 0.9, d1 = 1.8, d2 = 1.2, $fn = 24);
}
module panel_switch_window() {
    box([PANEL_SW_C[0] - PANEL_SW_WIN[0] / 2, LEFT_FACE - 1, PANEL_SW_C[1] - PANEL_SW_WIN[1] / 2],
        [PANEL_SW_C[0] + PANEL_SW_WIN[0] / 2, -CHAMBER_HY + 0.01, PANEL_SW_C[1] + PANEL_SW_WIN[1] / 2]);
}
// one pin standing on a face at the origin, toward +Z (the test plate) ...
module panel_switch_pin() {
    cylinder(h = PANEL_SW_PIN_L - 0.4, d = PANEL_SW_PIN_D);
    translate([0, 0, PANEL_SW_PIN_L - 0.41]) cylinder(h = 0.41, d1 = PANEL_SW_PIN_D, d2 = PANEL_SW_PIN_D - 0.8);
}
// ... and both in the case, on the inner face of the wall toward +Y (rooted 0.4 into the wall)
module panel_switch_pins() {
    for (sz = [-1, 1]) translate([PANEL_SW_C[0], -CHAMBER_HY, PANEL_SW_C[1] + sz * PANEL_SW_PITCH / 2]) rotate([-90, 0, 0]) {
        translate([0, 0, -0.4]) cylinder(h = 0.41, d = PANEL_SW_PIN_D);
        panel_switch_pin();
    }
}
// ---------- Elastic channel (head-side face) ----------
module elastic_bridges() {
    wall = LEFT_FACE + 0.3;
    for (x = ELASTIC_XS) difference() {
        hull() {
            translate([x, wall + 0.5, ELASTIC_Z]) cube([ELASTIC_W + 4.0, 1, ELASTIC_LEN + 4], center = true);
            translate([x, wall - ELASTIC_GAP - ELASTIC_BRIDGE_T / 2, ELASTIC_Z]) rounded_box3d([ELASTIC_W + 2.4, ELASTIC_BRIDGE_T, ELASTIC_LEN], 0.7);
        }
        translate([x, wall - ELASTIC_GAP / 2, ELASTIC_Z]) cube([ELASTIC_W, ELASTIC_GAP, ELASTIC_LEN + 10], center = true);
    }
}

// ---------- Bone arm socket ----------
module bone_socket_boss() { translate([29, -13.2 + ARM_DY, ARM_Z]) rounded_box3d([13.2, 5.4, 15.4], 2); }
module bone_socket_cut() { translate([29, -15 + ARM_DY, ARM_Z]) rounded_box3d([9.2, 6.3, 11.3], 1.1); }
module bone_cable_port() {
    translate([29, -CAV_HY + 2, ARM_Z]) rotate([90, 0, 0]) cylinder(h = 13, d = 3.8);
    // v0.27: flared on the inside, so the cable turns toward the boards without a square edge
    translate([29, -CAV_HY + 0.01, ARM_Z]) rotate([90, 0, 0]) cylinder(h = 1.2, d1 = 6.2, d2 = 3.8);
}

// ---------- Snap beams, lip, pins ----------
function snap_free(t) = t[0] - t[3] * t[1] / 2;              // free end of the beam (hook side)
function snap_root(t) = t[0] + t[3] * (t[1] / 2 + t[4]);
module snap_hooks() {
    for (t = SNAPS) both_walls(t[5]) {
        x0 = t[0] - t[1] / 2; x1 = t[0] + t[1] / 2; hz = t[2];
        box([x0, -HOOK_LEN, hz], [x1, 0.01, hz + SNAP_T]);
        // lead-in ramp toward the tip (~22 deg), 45 deg retention face toward the root
        yb = -HOOK_LEN + 0.1;
        translate([x0, 0, hz + SNAP_T - 0.01]) rotate([90, 0, 90]) linear_extrude(height = t[1])
            polygon([[yb, 0], [yb + 1.0, BUMP_H], [yb + 1.4, BUMP_H], [yb + 1.4 + BUMP_H, 0]]);
    }
}
module snap_reliefs() {
    // free the beam from the right-half wall on every side except its root
    for (t = SNAPS) both_walls(t[5]) {
        f = snap_free(t); r = snap_root(t); hz = t[2]; e = f - t[3] * 0.8;
        box([e, -0.01, hz + SNAP_T], [r, SNAP_DEPTH + SNAP_GAP, hz + SNAP_T + SNAP_GAP]);
        box([e, SNAP_DEPTH, hz - 0.01], [r, SNAP_DEPTH + SNAP_BACK_GAP, hz + SNAP_T + SNAP_GAP]);
        box([e, -0.01, hz - 0.01], [f, SNAP_DEPTH + SNAP_BACK_GAP, hz + SNAP_T + SNAP_GAP]);
        // in the nose the camera ribs reach the chamber roof: clear them under the beam so it can flex
        if (hz < CAV_HZ) box([min(e, r), -0.01, hz - SNAP_UNDER_GAP], [max(e, r), SNAP_DEPTH + SNAP_BACK_GAP, hz + 0.01]);
    }
}
module snap_recesses() {
    for (t = SNAPS) both_walls(t[5]) {
        x0 = t[0] - t[1] / 2 - 0.3; x1 = t[0] + t[1] / 2 + 0.3; hz = t[2];
        box([x0, -HOOK_LEN - 0.3, hz - 0.01], [x1, 0.01, hz + SNAP_T + SNAP_CLEAR]);
        // groove: covers the bump wherever it stands above the recess roof, so the closed case
        // carries no load; its +Y wall is the retention shoulder
        yb = -HOOK_LEN + 0.1;
        box([x0, yb + SNAP_CLEAR / BUMP_H - 0.06, hz + SNAP_T], [x1, yb + 1.4 + BUMP_H + 0.05, hz + SNAP_T + BUMP_H + 0.1]);
    }
}
module snap_webs() {
    // bridges the end slot, from the beam's free end to the wall, over the beam's back layers: the beam
    // prints as a bridge from root to web; a blade pushed down the end slot cuts it after printing
    for (t = SNAPS) both_walls(t[5]) {
        f = snap_free(t); hz = t[2]; e = f - t[3] * 0.8;
        box([e - t[3] * 0.01, SNAP_DEPTH - SNAP_WEB, hz], [f + t[3] * 0.01, SNAP_DEPTH + SNAP_BACK_GAP + 0.01, hz + SNAP_T]);
    }
}
module lip_band(x0, x1, hz, len) { box([x0, -len, hz], [x1, 0.01, hz + LIP_T]); }
module lips_right() {
    for (s = LIP_SEGMENTS) both_walls() lip_band(s[0], s[1], s[2], LIP_LEN);
    for (p = PINS) translate([p[0], 0.01, p[1]]) rotate([90, 0, 0]) {
        cylinder(h = PIN_LEN - 0.5, d = PIN_D);
        translate([0, 0, PIN_LEN - 0.51]) cylinder(h = 0.5, d1 = PIN_D, d2 = PIN_D - 0.8);
    }
}
module lip_recesses_left() {
    for (s = LIP_SEGMENTS) both_walls() box([s[0] - 0.3, -LIP_LEN - 0.3, s[2] - 0.01], [s[1] + 0.3, 0.01, s[2] + LIP_T + LIP_CLEAR]);
    for (p = PINS) translate([p[0], 0.01, p[1]]) rotate([90, 0, 0]) cylinder(h = PIN_LEN + 0.4, d = PIN_HOLE_D);
    translate([40.5, 0, -4]) rounded_box3d([6, 1.6, 5], 0.4);   // pry notch at the rear seam, clear of the pins
}

// ---------- Button pocket (right half) ----------
// A sleeve around a pocket open toward the cavity: the cap goes in first (head through its hole, flange
// against the wall), then the switch, then the lid, which stops on the step and backs the switch.
module switch_drawer_solid() {
    box([BUTTON_X - LID[0] / 2 - SLEEVE_T, LID_Y - LID_T, BUTTON_Z - LID[1] / 2 - SLEEVE_T],
        [BUTTON_X + LID[0] / 2 + SLEEVE_T, CAV_HY + 0.5, BUTTON_Z + LID[1] / 2 + SLEEVE_T]);
}
module switch_drawer_cut() {
    box([BUTTON_X - POCKET[0] / 2, LID_Y - 0.01, BUTTON_Z - POCKET[1] / 2], [BUTTON_X + POCKET[0] / 2, SW_TOP_Y + BUTTON_FLANGE_T + 0.05, BUTTON_Z + POCKET[1] / 2]);
    // the lid step: 0.15 per side (FDM prints holes small and plates big); a drop of glue holds the lid
    box([BUTTON_X - LID[0] / 2 - 0.15, LID_Y - LID_T - 1, BUTTON_Z - LID[1] / 2 - 0.15], [BUTTON_X + LID[0] / 2 + 0.15, LID_Y, BUTTON_Z + LID[1] / 2 + 0.15]);
    translate([BUTTON_X, SW_TOP_Y, BUTTON_Z]) rotate([-90, 0, 0]) cylinder(h = 10, d = BUTTON_HOLE_D);
    // finder ring around the button, to locate it by touch
    translate([BUTTON_X, RIGHT_FACE - 0.6, BUTTON_Z]) rotate([-90, 0, 0])
        difference() { cylinder(h = 2, d = 11.6); cylinder(h = 5, d = 9.0, center = true); }
}

// ---------- Camera cap (VARIANT "cap") ----------
CAP_X = CAM_BACK_X + 0.4;        // the joint: the whole camera board is in the cap
CAP_RING_L = 2.4;                // the ring goes this far into the body
CAP_BEAD = 0.3;                  // the bead on the ring, trapped by a groove in both halves
CAM_HOLE_D = 2.2;                // the camera's mounting holes (product brief)
CAM_PIN_D = 1.9;
CAM_POST_D = 3.6;
// v0.22: [Y, Z]; 2.0 in from the sides of the 25 side (now Y), rows 2.0 and 14.5 below the top edge
CAM_HOLES = [for (y = [CAM_Y0 - AI_CAM_W / 2 + 2.0, CAM_Y0 + AI_CAM_W / 2 - 2.0], d = [2.0, 14.5]) [y, CAM_EDGE_Z + AI_CAM_H - d]];
module cap_region() { box([-80, -50, -50], [CAP_X, 50, 50]); }
module body_region() { box([CAP_X, -50, -50], [80, 50, 50]); }
// the ring is two strips, above and below the board: the board has to pass between them to reach its posts
CAP_STRIP_Z = AI_CAM_W / 2 + 0.2;     // inner face of the strips, clear of the board edges
module cap_ring() {
    intersection() {
        union() {
            intersection() { chamber(-0.05); box([CAP_X - 0.01, -50, -50], [CAP_X + CAP_RING_L, 50, 50]); }
            // root: the strips run 1 mm back into the cap's own wall, so they are one piece with it
            intersection() { chamber(0.3); box([CAP_X - 1.0, -50, -50], [CAP_X, 50, 50]); }
            intersection() { chamber(CAP_BEAD - 0.05); box([CAP_X + 1.1, -50, -50], [CAP_X + 1.9, 50, 50]); }
        }
        union() { for (sz = [-1, 1]) box([CAP_X - 1, -50, sz * CAP_STRIP_Z], [CAP_X + CAP_RING_L + 1, 50, sz * 50]); }
    }
}
module cap_groove() {
    intersection() {
        difference() {
            intersection() { chamber(CAP_BEAD); box([CAP_X + 1.0, -50, -50], [CAP_X + 2.0, 50, 50]); }
            chamber(-1);
        }
        union() { for (sz = [-1, 1]) box([CAP_X, -50, sz * CAP_STRIP_Z], [CAP_X + 2.6, 50, sz * 50]); }
    }
}
module cam_posts() {
    for (h = CAM_HOLES) {
        translate([CHAMBER_FRONT_X - 0.5, h[0], h[1]]) rotate([0, 90, 0]) cylinder(h = CAM_FRONT_X - CHAMBER_FRONT_X + 0.5, d = CAM_POST_D);
        translate([CAM_FRONT_X - 0.01, h[0], h[1]]) rotate([0, 90, 0]) cylinder(h = AI_CAM_PCB_T - 0.1, d = CAM_PIN_D);
    }
}
module camera_cap() {
    difference() {
        union() {
            intersection() { difference() { outer_shell(); cavity(); } cap_region(); }
            cam_posts();
            cap_ring();
        }
        lens_opening();
    }
}

// ---------- Halves ----------
module left_body() {
    if (CAP) difference() { intersection() { left_body_full(); body_region(); } cap_groove(); }
    else left_body_full();
}
module right_body() {
    if (CAP) difference() { intersection() { right_body_full(); body_region(); } cap_groove(); }
    else right_body_full();
}
module left_body_full() {
    difference() {
        union() {
            intersection() { difference() { outer_shell(); cavity(); } half_space(-1); }
            if (!CAP) intersection() { camera_frame(); half_space(-1); }
            elastic_bridges();
            bone_socket_boss();
            slider_on_dot();
            panel_switch_pins();
        }
        lens_opening();
        rear_openings();
        panel_switch_window();
        snap_recesses();
        lip_recesses_left();
        bone_socket_cut();
        bone_cable_port();
    }
}

module right_body_full() {
    difference() {
        union() {
            intersection() { difference() { outer_shell(); cavity(); } half_space(1); }
            if (!CAP) intersection() { camera_frame(); half_space(1); }
            pads();
            switch_drawer_solid();
            snap_hooks();
            lips_right();
        }
        pad_positions() pad_socket();
        lens_opening();
        rear_openings();
        snap_reliefs();
        switch_drawer_cut();
    }
    snap_webs();
}

// ---------- Button cap ----------
// model frame: axis along +Y, flange face at SW_TOP_Y; a sunken ring on the head marks it
module button_cap() {
    // v0.14: just a cylinder glued onto the switch actuator (no inner flange), with a chamfered tip
    l = BUTTON_FLANGE_T + BUTTON_WALL + BUTTON_PROUD;
    rotate([-90, 0, 0]) {
        cylinder(h = l - 0.4, d = BUTTON_HEAD_D, $fn = 40);
        translate([0, 0, l - 0.41]) cylinder(h = 0.41, d1 = BUTTON_HEAD_D, d2 = BUTTON_HEAD_D - 0.8, $fn = 40);
    }
}
module button_cap_placed() { translate([BUTTON_X, SW_TOP_Y, BUTTON_Z]) button_cap(); }
// lid (part 06): a press fit in the step behind the switch, glued; its centre boss backs the switch body,
// the gap around it holds the soldered wires, and two notches at the leg sides let them out
module button_lid() {
    difference() {
        union() {
            translate([-LID[0] / 2, -LID_T, -LID[1] / 2]) cube([LID[0], LID_T, LID[1]]);
            translate([-LID_BOSS / 2, -0.01, -LID_BOSS / 2]) cube([LID_BOSS, WIRE_GAP + 0.01, LID_BOSS]);
        }
        for (sx = [-1, 1]) translate([sx * (LID[0] / 2 - 0.7), -LID_T / 2, 0]) cube([1.6, LID_T + 1, 2.4], center = true);
    }
}
module button_lid_placed() { translate([BUTTON_X, LID_Y, BUTTON_Z]) button_lid(); }

// ---------- Bone arm (v0.8 geometry, moved with the head-side face, 14 mm pocket) ----------
// The tube starts 0.4 clear of the socket boss (v0.10 had it 0.6 into the boss, so the arm did not seat)
ARM_OUT = -1.0;
ARM_R = 2.7;                     // tube outer radius
CABLE_R = 1.7;                   // v0.27: cable channel Ø3.4 (was Ø2.6), so the tube wall is 1.0
// v0.27: the cup is a separate part (08). Its boss takes a plug on the arm's end, along +X, like the case socket
CUP_JOINT_X = 55.3;              // socket mouth
CUP_PLUG = [4.4, 5.6, 5.6];      // the v0.27 plug: the cup's socket is sized from it (0.35 per side), and stays
CUP_PLUG_CLEAR = 0.35;
// v0.28 had 5.1 (0.6 per side), on the guess that the v0.27 socket printed tight: it was loose instead
CUP_PLUG_FIT = [4.4, 6.0, 6.0];  // v0.29: 0.15 per side
CUP_PLUG_R = 0.8;                // corner radius: under the socket's 1.1, so the corners do not bind first
CUP_PLUG_TEST = 6.0;             // side of the test plug (test_cup_plug_*), set from export
CUP_JOINT = [CUP_JOINT_X, TRANSDUCER_CENTER[1], TRANSDUCER_CENTER[2] + 0.6];   // joint axis point at the mouth
// from ARM_Z down to the cup: the v0.24 curve, scaled to the drop
// v0.27: it ends at the cup joint's mouth, on the joint axis
arm_pts = concat([for (p = [[29, -18, 0], [36.5, -18.2, 0.021], [44, -19, 0.139], [50, -20.4, 0.33]]) [p[0], p[1] + ARM_DY + ARM_OUT, ARM_Z + p[2] * ARM_DROP]],
                 [CUP_JOINT]);
module bone_outer() { for (i = [0 : len(arm_pts) - 2]) capsule(arm_pts[i], arm_pts[i + 1], ARM_R); }
// the cable channel: in through the case plug along -Y, then a 3 mm radius bend into the tube (v0.27: no
// square corner), along the tube and straight through the cup plug
function plug_bend(a) = [29 + 3 - 3 * cos(a), -16 + ARM_DY + ARM_OUT + 1 - 3 * sin(a), ARM_Z];
module bone_tunnel() {
    bend = [for (a = [0 : 22.5 : 90]) plug_bend(a)];
    capsule([29, -12.8 + ARM_DY, ARM_Z], bend[0], CABLE_R);
    for (i = [0 : len(bend) - 2]) capsule(bend[i], bend[i + 1], CABLE_R);
    capsule(bend[len(bend) - 1], arm_pts[1], CABLE_R);
    for (i = [1 : len(arm_pts) - 2]) capsule(arm_pts[i], arm_pts[i + 1], CABLE_R);
    translate(CUP_JOINT) rotate([0, 90, 0]) cylinder(h = CUP_PLUG[0] + 0.1, r = CABLE_R, $fn = 28);
}
// it starts 0.5 back from the mouth, inside the tube's end, so the two are one solid
module cup_plug(side = CUP_PLUG_FIT[1]) { translate(CUP_JOINT + [CUP_PLUG_FIT[0] / 2 - 0.25, 0, 0]) rounded_box3d([CUP_PLUG_FIT[0] + 0.5, side, side], CUP_PLUG_R); }
module cup_socket() {
    // from 2 mm outside the mouth (so its rounded end is not in the mouth) to 0.3 past the plug's tip
    translate(CUP_JOINT + [(CUP_PLUG[0] + 0.3 - 2) / 2, 0, 0])
        rounded_box3d([CUP_PLUG[0] + 0.3 + 2, CUP_PLUG[1] + 2 * CUP_PLUG_CLEAR, CUP_PLUG[2] + 2 * CUP_PLUG_CLEAR], 1.1);
    // the cable on into the pocket
    translate(CUP_JOINT) rotate([0, 90, 0]) cylinder(h = 12, r = CABLE_R, $fn = 28);
}
// plug: 0.35 clearance per side in the socket, no detent bumps (they jammed: the socket has no dimples);
// it reaches out to the tube. Push it in and fix it with a drop of glue if it is loose.
module bone_plug() {
    translate([29, -15.4 + ARM_DY, ARM_Z]) rounded_box3d([8.5, 6.5, 10.6], 1);   // reaches 0.3 short of the socket floor
    hull() {
        translate([29, -18.2 + ARM_DY, ARM_Z]) cube([8.5, 0.1, 6.0], center = true);
        translate(arm_pts[0]) sphere(r = ARM_R, $fn = 28);
    }
}
// cup frame: origin on the cup axis at the open face, +Z along the cup into it (= +Y in the model)
module at_cup() { translate([TRANSDUCER_CENTER[0], CUP_FACE_Y, TRANSDUCER_CENTER[2]]) rotate([-90, 0, 0]) children(); }
// the side the arm tube comes from, in the cup frame (model -X stays -X)
module transducer_cradle() { at_cup() cylinder(h = CUP_LEN, d = CUP_OUTER_D, $fn = 72); }
module transducer_pocket() {
    at_cup() translate([0, 0, -0.01]) cylinder(h = CUP_DEPTH + 0.01, d = CUP_D, $fn = 72);
    // the groove the grille bead drops into: square bottom, 45 degree flank toward the rim for the print
    at_cup() rotate_extrude($fn = 72) polygon([
        [CUP_OUTER_D / 2 + 1, GRILLE_GROOVE_Y[0] - 0.45], [CUP_OUTER_D / 2 - 0.45, GRILLE_GROOVE_Y[0]],
        [CUP_OUTER_D / 2 - 0.45, GRILLE_GROOVE_Y[1]], [CUP_OUTER_D / 2 + 1, GRILLE_GROOVE_Y[1]]]);
}
// Cover (part 07): a honeycomb disc on the cup rim; six fingers reach over the rim
// and click into the groove
module grille() {
    r_in = CUP_OUTER_D / 2 + GRILLE_CLEAR;
    difference() {
        union() {
            translate([0, 0, -GRILLE_T - GRILLE_RAISE]) cylinder(h = GRILLE_T, r = r_in + GRILLE_SKIRT_T, $fn = 72);
            // the skirt; at its tip the bead: a lead-in ramp at the tip, a square retention face behind it
            rotate_extrude($fn = 72) polygon([
                [r_in, -GRILLE_RAISE], [r_in + GRILLE_SKIRT_T, -GRILLE_RAISE], [r_in + GRILLE_SKIRT_T, GRILLE_SKIRT_L], [r_in, GRILLE_SKIRT_L],
                [r_in - GRILLE_BEAD - GRILLE_CLEAR, GRILLE_SKIRT_L - 0.5],
                [r_in - GRILLE_BEAD - GRILLE_CLEAR, GRILLE_GROOVE_Y[0] + 0.05], [r_in, GRILLE_GROOVE_Y[0] + 0.05]]);
        }
        // the sound holes, through the disc
        for (h = GRILLE_HOLES) translate([h[0], h[1], -GRILLE_T - GRILLE_RAISE - 1]) rotate([0, 0, 30])
            cylinder(h = GRILLE_T + 1.5, r = GRILLE_HOLE_FLAT / sqrt(3), $fn = 6);
        // six fingers: slots through the skirt, and none on the side of the arm tube
        for (a = [0 : 60 : 359]) rotate([0, 0, a + 30]) translate([r_in - 1, -0.6, 0.6 - GRILLE_RAISE]) cube([3, 1.2, GRILLE_SKIRT_L + GRILLE_RAISE + 1]);
        rotate([0, 0, 180]) translate([0, 0, -GRILLE_RAISE]) linear_extrude(height = GRILLE_SKIRT_L + GRILLE_RAISE + 1) polygon([[0, 0],
            [20 * cos(GRILLE_GAP_ANGLE / 2), 20 * sin(GRILLE_GAP_ANGLE / 2)], [20 * cos(GRILLE_GAP_ANGLE / 2), -20 * sin(GRILLE_GAP_ANGLE / 2)]]);
    }
}
module grille_placed() { at_cup() grille(); }
module bone_arm(cup_side = CUP_PLUG_FIT[1]) {
    difference() {
        union() {
            bone_plug();
            cup_plug(cup_side);
            // the arm stays 0.2 off the socket boss (v0.8 had it 0.6 inside the boss), and off the cup's boss
            difference() { bone_outer(); translate([29, -13.2 + ARM_DY, ARM_Z]) rounded_box3d([13.6, 5.8, 15.8], 2.2);
                           box([CUP_JOINT_X, -60, -40], [90, 10, 10]); }
        }
        bone_tunnel();
        translate([29, -13.6 + ARM_DY, ARM_Z]) rotate([90, 0, 0]) cylinder(h = 3.8, d = 2 * CABLE_R + 0.2, center = true);
    }
}
// Cup (part 08): the cup and, on its -X side, a boss with the socket for the arm's plug. The boss spans the
// cup's length (Y), so the part prints floor down with nothing hanging.
CUP_BOSS = [CUP_JOINT_X, TRANSDUCER_CENTER[0] - CUP_OUTER_D / 2 + 2.5];   // X from the mouth into the cup wall
module transducer_cup() {
    difference() {
        union() {
            transducer_cradle();
            hull() for (x = CUP_BOSS) translate([x, CUP_FACE_Y, CUP_JOINT[2] - CUP_PLUG[2] / 2 - CUP_PLUG_CLEAR - 1.4])
                cube([0.01, CUP_LEN, CUP_PLUG[2] + 2 * CUP_PLUG_CLEAR + 2.8]);
        }
        transducer_pocket();
        cup_socket();
    }
}

// ---------- Hardware mock-ups ----------
module hw_hat() {
    box([STACK_FRONT_X, HAT_BOTTOM_Y, -PI_W / 2], [STACK_REAR_X, HAT_TOP_Y, PI_W / 2]);
    box([STACK_FRONT_X + 8, HAT_BOTTOM_Y - HAT_UNDER, -PI_W / 2 + 6], [STACK_REAR_X - 8, HAT_BOTTOM_Y, PI_W / 2 - 6]);
    box([hat_x(BAT_X0), HAT_TOP_Y, -BAT[1] / 2], [hat_x(BAT_X0 + BAT[0]), HAT_TOP_Y + BAT[2], BAT[1] / 2]);
    box([hat_x(SW_BODY_X[0]), HAT_TOP_Y, SW_BODY_Z[0]], [hat_x(SW_BODY_X[1]), HAT_TOP_Y + SW_BODY_H, SW_BODY_Z[1]]);
    box([hat_x(USB_X[0]), HAT_TOP_Y, USB_Z[0]], [hat_x(USB_X[1]), HAT_TOP_Y + USB_H, USB_Z[1]]);
    box([hat_x(JST_X[0]), HAT_TOP_Y, JST_Z[0]], [hat_x(JST_X[1]), HAT_TOP_Y + JST_H, JST_Z[1]]);
}
// lever centre at +LEVER_TRAVEL/2 (OFF) or -LEVER_TRAVEL/2 (ON)
module hw_lever(on = false) {
    zc = (on ? -1 : 1) * LEVER_TRAVEL / 2;
    box([hat_x(-LEVER_TIP), HAT_TOP_Y + LEVER_Y[0], zc - LEVER_W / 2], [hat_x(SW_BODY_X[0]), HAT_TOP_Y + LEVER_Y[1], zc + LEVER_W / 2]);
}
module hw_screw_heads() { pad_positions() translate([0, HAT_BOTTOM_Y - SCREW_HEAD_H, 0]) rotate([-90, 0, 0]) cylinder(h = SCREW_HEAD_H, d = SCREW_HEAD_D); }
module hw_heatsink() {
    translate([STACK_REAR_X - HEATSINK_C[0] - HEATSINK[0] / 2, PI_TOP_Y, PI_W / 2 - HEATSINK_C[1] - HEATSINK[1] / 2]) cube([HEATSINK[0], HEATSINK[2], HEATSINK[1]]);
}
module hex_holed() { difference() { hex_y(HEX_AF, HEX_H); translate([0, HEX_H - 1.1, 0]) rotate([-90, 0, 0]) cylinder(h = 1.2, d = HEX_HOLE_D, $fn = 24); } }
module hw_hex() { pad_positions() translate([0, PI_TOP_Y, 0]) hex_holed(); }
// male header above the Pi, and the ports on its lower long edge; grow = clearance around them
module pi_tall_parts(grow = 0) {
    box([STACK_REAR_X - 57.9 - grow, PI_TOP_Y - 1, HEADER_Z[0] - grow], [STACK_REAR_X - 7.1 + grow, HEADER_TOP_Y + grow, HEADER_Z[1] + grow]);
    for (p = PI_PORTS) box([STACK_REAR_X - p[0] - p[1] / 2 - grow, PI_TOP_Y - 1, -PI_W / 2 - PI_PORT_OVERHANG - grow], [STACK_REAR_X - p[0] + p[1] / 2 + grow, PI_TOP_Y + PI_PARTS + grow, -PI_W / 2 + 5 + grow]);
}
module hw_pi() {
    box([STACK_FRONT_X, PI_BOTTOM_Y, -PI_W / 2], [STACK_REAR_X, PI_TOP_Y, PI_W / 2]);
    // low parts over the board. The Pi's drawing keeps a Ø6 ring free around each hole; the hex-socket posts
    // are wider (Ø8.2), so this assumes nothing low within their footprint (to check on the real board)
    difference() {
        box([STACK_FRONT_X, PI_TOP_Y, -PI_W / 2], [STACK_REAR_X, PI_TOP_Y + PI_PARTS_LOW, HEADER_Z[0]]);
        pad_positions() translate([0, PI_TOP_Y - 1, 0]) rotate([-90, 0, 0]) cylinder(h = PI_PARTS_LOW + 2, d = PAD_D + 0.4);
    }
    pi_tall_parts();
    box([STACK_REAR_X - 57.9, PI_BOTTOM_Y - HEADER_TAIL, HEADER_Z[0]], [STACK_REAR_X - 7.1, PI_BOTTOM_Y, HEADER_Z[1]]);
    // microSD card sticking out of the rear edge
    box([STACK_REAR_X - 4, PI_TOP_Y + 0.2, SD_ZC - 5.5], [STACK_REAR_X + SD_CARD_OUT, PI_TOP_Y + 1.2, SD_ZC + 5.5]);
    // standoffs between the boards
    pad_positions() translate([0, HAT_TOP_Y, 0]) hex_y(5.0, BOARD_GAP);
}
module hw_camera(squeeze = 0) {
    hy = AI_CAM_W / 2;
    difference() {
        box([CAM_FRONT_X, CAM_Y0 - hy, CAM_EDGE_Z + squeeze], [CAM_BACK_X, CAM_Y0 + hy, CAM_EDGE_Z + AI_CAM_H - squeeze]);
        for (h = CAM_HOLES) translate([CAM_FRONT_X - 1, h[0], h[1]]) rotate([0, 90, 0]) cylinder(h = 4, d = CAM_HOLE_D);
    }
    translate([CAM_FRONT_X - AI_CAM_HOLDER[1], LENS_Y - AI_CAM_HOLDER[0] / 2, LENS_Z - AI_CAM_HOLDER[0] / 2]) cube([AI_CAM_HOLDER[1], AI_CAM_HOLDER[0], AI_CAM_HOLDER[0]]);
    translate([CAM_FRONT_X, LENS_Y, LENS_Z]) rotate([0, -90, 0]) cylinder(h = AI_CAM_BARREL_REACH, d = AI_CAM_BARREL_D);
    box([CAM_BACK_X, CAM_Y0 - AI_CAM_CONN_W / 2, CAM_EDGE_Z], [CAM_CONN_BACK_X, CAM_Y0 + AI_CAM_CONN_W / 2, CAM_EDGE_Z + AI_CAM_CONN_H]);
    // v0.22: the small part on the front, in the corner of the connector edge and the +Y edge (size assumed,
    // inside the measured corner: 3.5 x 7), so cam_insert sweeps it through the rib
    box([CAM_FRONT_X - 1.5, CAM_Y0 + AI_CAM_W / 2 - 3.0, CAM_EDGE_Z + 0.5], [CAM_FRONT_X, CAM_Y0 + AI_CAM_W / 2 - 0.5, CAM_EDGE_Z + 6.5]);
}
module hw_switch() {
    box([BUTTON_X - SWITCH_W / 2, SW_BASE_Y, BUTTON_Z - SWITCH_W / 2], [BUTTON_X + SWITCH_W / 2, SW_BASE_Y + SWITCH_BODY_T, BUTTON_Z + SWITCH_W / 2]);
    translate([BUTTON_X, SW_BASE_Y + SWITCH_BODY_T - 0.01, BUTTON_Z]) rotate([-90, 0, 0]) cylinder(h = SWITCH_T - SWITCH_BODY_T + 0.01, d = SWITCH_ACT_D);
    // SMD legs on the X sides, flush with the base
    box([BUTTON_X - SWITCH_LEG_SPAN / 2, SW_BASE_Y, BUTTON_Z - 1.6], [BUTTON_X + SWITCH_LEG_SPAN / 2, SW_BASE_Y + 0.4, BUTTON_Z + 1.6]);
}
module hw_transducer() { at_cup() translate([0, 0, CUP_DEPTH - TRANSDUCER_H - 0.3]) cylinder(h = TRANSDUCER_H, d = TRANSDUCER_D, $fn = 48); }
module hardware() {
    color([.15, .35, .8]) hw_hat();
    color("red") hw_lever();
    color("silver") hw_screw_heads();
    color("goldenrod") hw_hex();
    color("silver") hw_heatsink();
    color([.1, .55, .2]) hw_pi();
    color([.2, .2, .25]) hw_camera();
    color("white") hw_switch();
    color("orange") hw_transducer();
}
module hw_all() { hw_hat(); hw_lever(); hw_pi(); hw_camera(); hw_switch(); hw_screw_heads(); hw_heatsink(); }

module assembly() {
    color("#2c2c2c") translate([0, -EXPLODE, 0]) left_body();
    color("#4a4a4a", 0.55) translate([0, EXPLODE, 0]) right_body();
    color("#d9d9d9") translate([0, EXPLODE, 0]) button_cap_placed();
    color("#bdbdbd") translate([0, -EXPLODE, 0]) grille_placed();
    if (CAP) color("#3a3a3a") translate([-EXPLODE, 0, 0]) camera_cap();
    color("#1b1b1b") translate([0, -EXPLODE, 0]) bone_arm();
    color("#2a2a2a") translate([EXPLODE / 2, -EXPLODE, 0]) transducer_cup();
    if (SHOW_HW) hardware();
}

// ---------- Print orientation ----------
// left half: rests on the flat tops of the arm boss and the elastic bridges (3.8 proud of the
// head-side face), with supports under the face; right half: on its flat outer face
module print_left() { translate([0, 0, -LEFT_FACE + 3.8]) rotate([90, 0, 0]) left_body(); }
module print_right() { translate([0, 0, RIGHT_FACE]) rotate([-90, 0, 0]) right_body(); }
// Test print: only the nose of each half, cut in front of the stack, to try the camera before the whole case
NOSE_TEST_CUT_X = -28.0;
module nose_test_cut() { box([-100, -50, -50], [NOSE_TEST_CUT_X, 50, 50]); }
// Test print for the panel slide switch that replaces the HAT's switch (2026-10-29): a plate as thick as the
// head-side wall with the 4.2 wide window, and two pins for the flange's screw holes on the inside. The v0.18
// coupon tried 13.0..14.0; 14.0 was the closest and still 0.5 short. Glue holds it.
PANEL_SW_WIN = [4.2, 7.4];        // window across (X in the case) and along the travel (Z)
PANEL_SW_PITCH = 14.8;            // v0.18 test: 14.0 + 0.5; v0.19 tests: 14.5, 14.7, then 14.8
PANEL_SW_PIN_D = 2.3;             // v0.18 test: 1.5 too thin; v0.19 tests: 3.0, 2.9, 2.7, then 2.3
PANEL_SW_PIN_L = 2.0;
module print_panel_switch_test() {
    wall = -LEFT_FACE - CHAMBER_HY;          // the head-side wall where the window goes (1.3)
    size = [10, 26];
    difference() {
        cube([size[0], size[1], wall]);
        translate([size[0] / 2 - PANEL_SW_WIN[0] / 2, size[1] / 2 - PANEL_SW_WIN[1] / 2, -1])
            cube([PANEL_SW_WIN[0], PANEL_SW_WIN[1], wall + 2]);
    }
    for (sy = [-1, 1]) translate([size[0] / 2, size[1] / 2 + sy * PANEL_SW_PITCH / 2, wall - 0.01]) panel_switch_pin();
}

// Test print: hex sockets from 3.0 to 5.5 across flats, 1.5 deep, to find the one the standoff above the
// Pi drops into (v0.12 test: 2.2 was not it). Socket n (1..6) has n dots in front of it.
HEX_TEST_AF = [3.0, 3.5, 4.0, 4.5, 5.0, 5.5];
module print_hex_sizes() {
    pitch = 10;
    difference() {
        union() {
            translate([0, -5, 0]) cube([pitch * len(HEX_TEST_AF), 15, 1.2]);
            for (i = [0 : len(HEX_TEST_AF) - 1]) translate([i * pitch + pitch / 2, 0, 0])
                cylinder(h = 4, d = HEX_TEST_AF[i] * 2 / sqrt(3) + 2.4, $fn = 48);
        }
        for (i = [0 : len(HEX_TEST_AF) - 1]) translate([i * pitch + pitch / 2, 0, 4 - 1.5])
            rotate([0, 0, 30]) cylinder(h = 2, r = HEX_TEST_AF[i] / sqrt(3), $fn = 6);
    }
    for (i = [0 : len(HEX_TEST_AF) - 1], j = [0 : i]) translate([i * pitch + pitch / 2 + (j - i / 2) * 1.5, 7, 0.8])
        cylinder(h = 1.0, d = 1.0, $fn = 16);
}

// Test print: the outer wall under the Pi with its four posts, to try the stack in the sockets
module print_pads_test() {
    translate([0, 0, RIGHT_FACE]) rotate([-90, 0, 0]) intersection() {
        right_body();
        union() {
            box([PI_CX - PI_HOLE_X - 4, RIGHT_FACE - WALL - 0.01, -PI_HOLE_Z - 4], [PI_CX + PI_HOLE_X + 4, RIGHT_FACE + 1, PI_HOLE_Z + 4]);
            pad_positions() translate([0, PAD_MOUTH_Y - 0.5, 0]) rotate([-90, 0, 0]) cylinder(h = 30, d = PAD_D + 0.02);
        }
    }
}
// the head-side face lies flat on the bed; the raised ON dot under the slider window is cut off
module print_nose_left() {
    intersection() {
        translate([0, 0, -LEFT_FACE]) rotate([90, 0, 0]) intersection() { left_body(); nose_test_cut(); }
        box([-100, -100, 0], [100, 100, 100]);
    }
}
module print_nose_right() { translate([0, 0, RIGHT_FACE]) rotate([-90, 0, 0]) intersection() { right_body(); nose_test_cut(); } }
module print_button() { rotate([90, 0, 0]) button_cap(); }
// ---------- Focus tool (part 09) ----------
// The camera's own focus tool, copied (measured by the user): four prongs, 1.5 wide, evenly spaced around a
// Ø7 hub, 9.8 across their outsides; here 4 mm long so they reach the lens through the nose. The hub is a
// tube so it does not press on the glass. Printed knob down, prongs up.
FOCUS_HUB_D = 7.0;
FOCUS_HUB_BORE = 5.0;
FOCUS_PRONG_W = 1.5;
FOCUS_PRONG_L = 4.0;
FOCUS_OUTER_D = 9.8;
FOCUS_KNOB_D = 16.0;
FOCUS_KNOB_H = 5.0;
module focus_tool(outer_d = FOCUS_OUTER_D) {
    difference() {
        union() {
            // the knob, with grip grooves around it
            difference() {
                cylinder(h = FOCUS_KNOB_H, d = FOCUS_KNOB_D, $fn = 64);
                for (a = [0 : 30 : 359]) rotate([0, 0, a]) translate([FOCUS_KNOB_D / 2 + 0.3, 0, -1]) cylinder(h = FOCUS_KNOB_H + 2, d = 2.0, $fn = 16);
            }
            translate([0, 0, FOCUS_KNOB_H - 0.01]) {
                cylinder(h = FOCUS_PRONG_L + 0.01, d = FOCUS_HUB_D, $fn = 48);
                intersection() {
                    cylinder(h = FOCUS_PRONG_L + 0.01, d = outer_d, $fn = 64);
                    for (a = [0 : 90 : 359]) rotate([0, 0, a]) translate([0, -FOCUS_PRONG_W / 2, 0]) cube([outer_d, FOCUS_PRONG_W, FOCUS_PRONG_L + 0.01]);
                }
            }
        }
        translate([0, 0, FOCUS_KNOB_H - 1]) cylinder(h = FOCUS_PRONG_L + 2, d = FOCUS_HUB_BORE, $fn = 40);
    }
}
module print_focus_tool() { focus_tool(); }
module print_focus_tool_thin() { focus_tool(8.2); }
module print_grille() { translate([0, 0, GRILLE_T + GRILLE_RAISE]) grille(); }   // cover: disc down, fingers up
// the cap stands on its front face
module print_cap() { translate([0, 0, -NOSE_X + 0.15]) rotate([0, -90, 0]) camera_cap(); }   // the loft's end slice reaches 0.15 past NOSE_X
// lying down; the offset is the measured lowest point of the rotated arm (export.sh checks that
// every print part sits on the bed, so a change that moves the arm fails loudly)
BONE_PRINT_Z = ARM_DY - 13.76 + 1.601;   // follows the arm when the head-side face moves
module print_bone() { translate([0, 0, BONE_PRINT_Z]) rotate([-90, 0, 0]) bone_arm(); }
// test: the arm's last 2 mm and its cup plug, lying as the arm prints (the plug's top flat on the bed)
module print_cup_plug_test() {
    translate([0, 0, CUP_JOINT[1] + CUP_PLUG_TEST / 2]) rotate([-90, 0, 0])
        intersection() { bone_arm(CUP_PLUG_TEST); box([CUP_JOINT_X - 2, -60, -40], [70, CUP_JOINT[1] + CUP_PLUG_TEST / 2, 10]); }
}
// cup floor down, open face up
module print_cup() { translate([-TRANSDUCER_CENTER[0], -TRANSDUCER_CENTER[2], CUP_FACE_Y + CUP_LEN]) rotate([-90, 0, 0]) transducer_cup(); }

// ---------- Interference checks: every one of these must render EMPTY (or zero-volume contact) ----------
module check(name) {
    if (name == "halves") intersection() { left_body(); right_body(); }
    else if (name == "left_hw") intersection() { left_body(); union() { hw_all(); hw_hex(); } }
    else if (name == "right_hw") intersection() { right_body(); hw_all(); }
    else if (name == "pads_hex") intersection() { right_body(); hw_hex(); }
    else if (name == "button") intersection() { button_cap_placed(); union() { left_body(); right_body(); hw_switch(); hw_pi(); } }
    else if (name == "panel_switch") intersection() { panel_switch_pins(); union() { right_body(); hw_all(); hw_hex(); flex_keepout(); } }
    else if (name == "flex") intersection() { flex_keepout(); union() { left_body(); right_body(); hw_hat(); hw_hex(); } }
    else if (name == "hw_self") intersection() { hw_hat(); hw_pi(); }
    else if (name == "bone") intersection() { bone_arm(); union() { left_body(); hw_transducer(); transducer_cup(); } }
    else if (name == "cup") intersection() { transducer_cup(); union() { left_body(); hw_transducer(); } }
    // the cup goes onto the arm's plug moving -X
    else if (name == "cup_insert") intersection() { bone_arm(); union() for (dx = [0 : 0.5 : 6]) translate([dx, 0, 0]) transducer_cup(); }
    else if (name == "drawer_pi") intersection() { union() { switch_drawer_solid(); hw_switch(); } union() { hw_pi(); hw_hex(); hw_heatsink(); } }
    // assembly paths, not just the final positions. The cap goes up low in the bay (flange against the
    // backing), then steps out into its hole: those two legs are the whole path
    // the cap, then the switch, go straight into the pocket from the cavity (moving +Y)
    else if (name == "cap_insert") intersection() { right_body(); union() for (dy = [-8 : 0.5 : 0]) translate([BUTTON_X, SW_TOP_Y + dy, BUTTON_Z]) button_cap(); }
    else if (name == "switch_insert") intersection() { union() { right_body(); button_cap_placed(); } union() for (dy = [-8 : 0.5 : 0]) translate([0, dy, 0]) hw_switch(); }
    else if (name == "grille") intersection() { grille_placed(); union() { bone_arm(); transducer_cup(); hw_transducer(); left_body(); } }
    else if (name == "clamp") intersection() { left_body(); hw_screw_heads(); }
    // the camera goes into the right half moving +Y, then the left half closes over it (relative -Y)
    else if (name == "cap_hw" && CAP) intersection() { camera_cap(); union() { hw_all(); hw_hex(); } }
    else if (name == "cap_halves" && CAP) intersection() { camera_cap(); union() { left_body(); right_body(); } }
    // the cap (camera already on its posts) goes into the right half moving +Y, its bead sliding down the
    // groove; then the left half closes over it (relative -Y)
    else if (name == "cap_mount" && CAP) union() {
        intersection() { right_body(); union() for (dy = [-14 : 0.5 : 0]) translate([0, dy, 0]) union() { camera_cap(); hw_camera(); } }
        intersection() { left_body(); union() for (dy = [0 : 0.5 : 14]) translate([0, dy, 0]) union() { camera_cap(); hw_camera(); } } }
    else if (name == "cam_insert" && CAP) intersection() { camera_cap(); union() for (dx = [0 : 0.5 : 3]) translate([dx, 0, 0]) hw_camera(); }
    else if (name == "cam_insert") union() {
        intersection() { right_body(); union() for (dy = [-14 : 0.5 : 0]) translate([0, dy, 0]) hw_camera(); }
        intersection() { left_body(); union() for (dy = [0 : 0.5 : 14]) translate([0, dy, 0]) hw_camera(); } }
    // the stack goes into the right half moving +Y (Pi side first): the hex standoffs into the pads
    else if (name == "stack_insert") intersection() { right_body(); pad_positions() for (dy = [-6 : 0.25 : 0]) translate([0, PI_TOP_Y + dy, 0]) hex_holed(); }
    else assert(false, str("unknown check: ", name));
}

if (PART == "left") left_body();
else if (PART == "cap") camera_cap();
else if (PART == "print_cap") print_cap();
else if (PART == "right") right_body();
else if (PART == "bone") union() { bone_arm(); transducer_cup(); }
else if (PART == "cup") transducer_cup();
else if (PART == "print_cup") print_cup();
else if (PART == "print_cup_plug_test") print_cup_plug_test();
else if (PART == "print_focus_tool") print_focus_tool();
else if (PART == "print_focus_tool_thin") print_focus_tool_thin();
else if (PART == "button") button_cap();
else if (PART == "button_placed") button_cap_placed();
else if (PART == "print_left") print_left();
else if (PART == "print_right") print_right();
else if (PART == "print_nose_left") print_nose_left();
else if (PART == "print_pads_test") print_pads_test();
else if (PART == "print_hex_sizes") print_hex_sizes();
else if (PART == "print_panel_switch_test") print_panel_switch_test();
else if (PART == "print_nose_right") print_nose_right();
else if (PART == "print_bone") print_bone();
else if (PART == "print_button") print_button();
else if (PART == "print_grille") print_grille();
else if (PART == "grille") grille_placed();
else if (PART == "lid_placed") button_lid_placed();
else if (PART == "hardware") hardware();
else if (PART == "none") { }
else if (len(PART) > 6 && PART[0] == "c" && PART[1] == "h" && PART[5] == "_") check(chr([for (i = [6 : len(PART) - 1]) ord(PART[i])]));
else assembly();
