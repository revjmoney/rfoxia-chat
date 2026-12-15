// Simian MultiNav+ snap-together case for the RFOXiA MultiNav Pro+ BLE board (V3.2, 39 x 51 mm)
// Copyright (c) 2026 Rev. J. Money / JMSCNC. PolyForm Noncommercial 1.0.0.
//
// Stack, bottom to top: tray (LiPo + 3.3 V regulator) -> board on 4 standoffs -> lid with 0.96" OLED window.
// Openings: SMA antenna (top edge) and the ST-Link programming port (right side). Nothing else.
// Print: one color (PETG or ASA), two parts. Corner guards are part of the base.
// Set PART to "base", "lid" or "all" and export each STL.
//
// ALL OFFSETS ARE FROM PHOTOS. Check them with calipers before printing (see the CHECK lines).

PART = "all";      // "base" | "lid" | "cover" | "all"
$fn  = 48;

// ---------- board ----------
pcb_w   = 39;      // silkscreen "39mm"
pcb_h   = 51;      // silkscreen "51mm"
pcb_t   = 1.6;
hole_d  = 3.2;     // CHECK: corner mounting holes
hole_in = 3.6;     // CHECK: hole centre from each edge
comp_top= 10;      // tallest part above the PCB (SWD box header). CHECK

// SMA, measured from the left edge of the board (front view, antenna up)
sma_x   = 12.5;    // CHECK
sma_d   = 7.0;     // hole for the SMA barrel / nut

// SWD box header on the right edge, measured from the TOP edge
swd_y0  = 4;       // CHECK
swd_len = 21;      // CHECK
swd_over= 4;       // how far the shroud sticks out past the PCB edge. CHECK

// CON4 (GNSS) on the right side, from the top edge
con4_y0 = 27;      // CHECK
con4_len= 14;

// CON3 (sensors) on the bottom edge, from the left edge
con3_x0 = 13;      // CHECK
con3_len= 14;

// ---------- power + OLED ----------
bat     = [40, 30, 8.5];   // 1S LiPo pouch (e.g. 803040). Change to suit.
oled_pcb= [27.5, 27.8];    // common 0.96" SSD1306 I2C module
oled_win= [24, 13];        // visible area cut-out
oled_hole_pitch = [23.5, 23.8];   // CHECK: centre-to-centre of the 4 corner holes on your module
oled_cy = 2.4 + 16;               // window centre, from the lid's bottom (CON3) edge
oled_glass_off = 0;               // CHECK: how far the lit area sits off the module centre, toward the pins (+)
oled_t  = 4.5;             // module thickness incl. glass

// ---------- shell ----------
wall    = 2.4;
floor_t = 2.0;
clear   = 0.5;     // gap around the board
r_out   = 5;       // corner radius
fin_n   = 6;       // cooling/grip fins on the left side

in_w = pcb_w + swd_over + 2*clear;          // interior, X
clip_y = [ (pcb_h + 2*clear + 4.8)*0.22, (pcb_h + 2*clear + 4.8)*0.78 - 7.4 ];   // clip positions along Y
in_h = pcb_h + 2*clear;                     // interior, Y
bay_h   = bat[2] + 3;                       // battery bay height under the board
stand_h = floor_t + bay_h;                  // PCB bottom height
lid_gap = comp_top + 4.5;                   // space above the PCB (room for the ST-Link plug under the side rail)
rail    = 3.6;                              // solid strip left along the top of the right wall for the clips
bead    = 3.2;                              // corner-guard bead pitch
base_h  = stand_h + pcb_t + lid_gap;        // base wall height
lid_t   = 2.4;
out_w = in_w + 2*wall;
out_h = in_h + 2*wall;

// board origin inside the base (front-left corner of the PCB)
bx = wall + clear;
by = wall + clear;

// programming-port window (right wall)
win_y0 = by + pcb_h - swd_y0 - swd_len - 1;
win_y1 = min(by + pcb_h - swd_y0 + 1, out_h - 9);
win_z0 = stand_h - 1;
win_z1 = base_h - rail;

module rbox(w, h, z, r) {
  hull() for (x=[r, w-r], y=[r, h-r]) translate([x, y, 0]) cylinder(r=r, h=z);
}
// rounded box with 45-degree chamfers on the bottom (cb) and top (ct) edges: prints without supports
module cbox(w, h, z, r, cb=0.6, ct=0.6) {
  hull() {
    translate([cb, cb, 0])      rbox(w - 2*cb, h - 2*cb, 0.01, max(r - cb, 0.5));
    translate([0, 0, cb])       rbox(w, h, z - cb - ct, r);
    translate([ct, ct, z-0.01]) rbox(w - 2*ct, h - 2*ct, 0.01, max(r - ct, 0.5));
  }
}

// ---------- base ----------
module base() {
  difference() {
    union() {
      cbox(out_w, out_h, base_h, r_out, 0.6, 0.6);
      // slim corner guards: a stack of beads, each tapering in at ~25 deg top and bottom (no overhangs)
      for (x=[-1.2, out_w - 8.8], y=[-1.2, out_h - 8.8], z=[0:bead:base_h - bead])
        translate([x, y, z]) hull() {
          translate([0.6, 0.6, 0])            rbox(8.8, 8.8, 0.01, 2.6);
          translate([0, 0, bead/2 - 0.3])     rbox(10, 10, 0.6, 3.2);
          translate([0.6, 0.6, bead - 0.01])  rbox(8.8, 8.8, 0.01, 2.6);
        }
      // grip fins on the left side: rounded, tapering into the wall at the bottom and top
      for (i=[0:fin_n-1]) translate([0, out_h*0.25 + i*(out_h*0.5/(fin_n-1)), 0]) hull() {
        translate([0.3, 0, floor_t + 1])            rotate([0,0,0]) cylinder(d=1.6, h=0.01);
        translate([-1.2, 0, floor_t + 3.5])         cylinder(d=1.6, h=base_h - floor_t - 10);
        translate([0.3, 0, base_h - 4])             cylinder(d=1.6, h=0.01);
      }
    }
    // hollow
    translate([wall, wall, floor_t]) rbox(in_w, in_h, base_h, max(r_out-wall, 1));
    // pry notches, middle of the left and right sides: slip a flathead or knife tip in and twist.
    // Sloped floor, so they print without support.
    for (side=[0,1]) translate([side ? out_w + 0.01 : -0.01, out_h/2 - 4, base_h]) mirror([side ? 1 : 0, 0, 0])
      hull() { translate([0, 0, -1.6]) cube([0.01, 8, 1.7]); translate([wall*0.9, 0, -0.01]) cube([0.01, 8, 0.1]); }

    // SMA, top edge
    translate([bx + sma_x, out_h - wall - 1, stand_h + pcb_t + 3.2]) rotate([-90,0,0]) cylinder(d=sma_d, h=wall+2);
    translate([bx + sma_x - sma_d/2, out_h - wall - 1, stand_h + pcb_t + 3.2]) cube([sma_d, wall+2, base_h]);

    // right side: ONE window covering the ST-Link SWD header and CON4, so no loose strip between them.
    // It stops under a solid top rail that carries the lid clip pockets.
    translate([out_w - wall - 1, win_y0, win_z0]) cube([wall + 4, win_y1 - win_y0, win_z1 - win_z0]);


    // snap pockets on the inside of the walls for the lid hooks (2 per long side)
    for (y=clip_y, side=[0,1])
      translate([side ? out_w - wall - 0.01 : wall + 0.01, y - 0.3, base_h - 3.5]) mirror([side ? 0 : 1, 0, 0])
        hull() { cube([1.1, 8, 0.8]); translate([0, 0, 1.9]) cube([0.01, 8, 0.01]); }   // 45-deg roof
  }

  // PCB standoffs, with M3 self-tap holes (or 2.5 mm for M2.5)
  for (x=[hole_in, pcb_w - hole_in], y=[hole_in, pcb_h - hole_in])
    translate([bx + x, by + y, floor_t]) difference() {
      cylinder(d=6.5, h=bay_h);
      translate([0,0,1]) cylinder(d=2.6, h=bay_h);
    }

  // battery retaining ribs
  translate([out_w/2 - bat[0]/2 - 1.2, out_h/2 - bat[1]/2 - 1.2, floor_t]) difference() {
    cube([bat[0] + 2.4, bat[1] + 2.4, 3]);
    translate([1.2, 1.2, -1]) cube([bat[0], bat[1], 5]);
    translate([bat[0]*0.3, -1, -1]) cube([bat[0]*0.4, bat[1] + 5, 5]);   // wire exits
  }
}

// ---------- lid ----------
module lid() {
  difference() {
    union() {
      cbox(out_w, out_h, lid_t, r_out, 0.8, 0.6);   // printed top-face down: chamfered edges
      // inner lip that locates in the base
      translate([wall + 0.25, wall + 0.25, -2]) difference() {
        rbox(in_w - 0.5, in_h - 0.5, 2, max(r_out - wall, 1));
        translate([1.6, 1.6, -1]) rbox(in_w - 3.7, in_h - 3.7, 4, 1);
      }
    }
    // OLED window, lower half of the lid (over the CON3 end); chamfered so it prints top-down cleanly
    translate([out_w/2, oled_cy, -1]) hull() {
      translate([-oled_win[0]/2, -oled_win[1]/2, 0]) cube([oled_win[0], oled_win[1], 0.01]);
      translate([-oled_win[0]/2 - 0.8, -oled_win[1]/2 - 0.8, lid_t + 1.99]) cube([oled_win[0] + 1.6, oled_win[1] + 1.6, 0.01]);
    }
    // LED / logo light bar
    translate([out_w/2 - 6, wall + 4, lid_t - 0.6]) cube([12, 1.6, 1]);
  }
  // snap clips: flexible tabs hanging down with a double-ramp hook. The lower ramp snaps in when
  // you press the lid on; the upper ramp (about 35 deg) lets it pop out when you pry at the notches.
  for (y=clip_y, side=[0,1])
    translate([side ? out_w - wall - 0.3 : wall + 0.3, y, 0]) mirror([side ? 0 : 1, 0, 0]) {
      translate([-1.4, 0, -3.8]) cube([1.4, 7.4, 3.8]);                     // tab
      hull() {                                                             // hook
        translate([0, 0, -3.4]) cube([0.01, 7.4, 1.7]);
        translate([0.75, 0, -2.9]) cube([0.01, 7.4, 0.5]);
      }
    }
  // OLED mounting pegs (M2 holes) hanging under the lid
  for (dx=[-1,1], dy=[-1,1])
    // pegs are centred on the module, which sits oled_glass_off away from the window centre;
    // the holes are above and below the glass, so the pegs stay clear of the window
    translate([out_w/2 + dx*oled_hole_pitch[0]/2, oled_cy - oled_glass_off + dy*oled_hole_pitch[1]/2, -3])
      difference() { cylinder(d=4.2, h=3); translate([0,0,-1]) cylinder(d=1.7, h=5); }
}

// ---------- snap-in cover for the programming port ----------
// Printed flat on its face. The plug fits the window with 0.15 mm play; two springy side
// fingers with small hooks catch behind the wall. Fingernail or knife tip in the slot to pop it out.
module cover() {
  w = win_y1 - win_y0;  h = win_z1 - win_z0;  c = 0.15;
  difference() {
    union() {
      translate([-0.8, -0.8, 0]) cbox(w + 1.6, h + 1.6, 1.2, 1.2, 0.4, 0.2);  // face plate, overlaps 0.8 mm
      translate([c, c, 1.2]) cube([w - 2*c, h - 2*c, wall - 0.2]);         // plug body
      // spring fingers on the long edges, with hooks past the inside of the wall
      for (side=[0,1]) translate([w*0.25, side ? h - c - 1.0 : c, 1.2]) {
        cube([w*0.5, 1.0, wall + 1.6]);
        translate([0, side ? 0.6 : -0.6, wall + 0.1]) hull() {
          cube([w*0.5, 1.0, 0.01]);
          translate([0, side ? -0.6 : 0.6, 1.2]) cube([w*0.5, 1.0, 0.01]);
        }
      }
    }
    // relief cuts so the fingers can flex
    for (side=[0,1]) translate([w*0.25 - 0.6, side ? h - c - 2.4 : c + 1.0, 1.2])
      cube([w*0.5 + 1.2, 1.4, wall + 2]);
    // end cuts so each finger is free on three sides and only joined to the face plate
    for (side=[0,1], x=[w*0.25 - 0.6, w*0.75]) translate([x, side ? h - c - 2.4 : -1, 1.2])
      cube([0.6, 3.4 + c, wall + 4]);
    // pry slot on the face
    translate([w/2 - 4, -1.2, 0.6]) cube([8, 1.4, 1]);
  }
}

if (PART == "base")   base();
if (PART == "cover")  cover();
if (PART == "lid")    lid();
if (PART == "all") {
  base();
  translate([0, 0, base_h + 12]) lid();
}

echo(str("Outside: ", out_w, " x ", out_h, " x ", base_h + lid_t, " mm"));
