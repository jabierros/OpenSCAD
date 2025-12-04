//use <rack_profile.scad> // Used only for parameter definitions, not geometry generation
$t=1;
SHOW_VISUALIZATIONS = false;
// --- Animation Setup ---
is_rack_tool = false; 

//CUTTER_STL_FILENAME="Rack_tool_m1_a20_z20_w7.stl";
CUTTER_STL_FILENAME="Pinion_tool_m1_a20_z22_w7.stl";

// --- System Parameters ---
m = 1; 
z = 10;
z_tool = 22;                 
pressure_angle = 20;
gear_width = 5;

beta=0;

is_internal = false;

// --- Calculation ---
R_pitch = (z * m) / 2;

// Blank Radius Overrides (Set to > 0 on command line to override defaults)
R_blank_cli = -1;
R_in_blank_cli = -1;

// R_blank: If R_blank_cli > 0 (set by user), use that value. Otherwise, use the formula.
R_blank = (R_blank_cli > 0) 
    ? R_blank_cli 
    : (R_pitch + 2 * m); // Outer radius default: R_pitch + 3m

// R_in_blank: If R_in_blank_cli > 0, use that value. Otherwise, use the formula.
R_in_blank = (R_in_blank_cli > 0) 
    ? R_in_blank_cli 
    : 0; // Inner radius default: R_pitch - 2m

//R_blank = R_pitch + 3 * m; // Outer radius of the blank
//R_in_blank=R_pitch-2*m;

// Define the full range of motion for the simulation
total_rotation = 360; 
max_steps = 16*z;       

// Map time $t (0..1) to the current progress
current_progress_idx = floor($t * max_steps); 
current_angle = $t * total_rotation;

// Calculate the centering offset (must be applied here since the STL is not translated)
rack_trans_offset = 0;
x=0.001;


rot_rel = 0;
trans_rel = 0;
R_pitch_pinion = z_tool*m/2;
        
// Assuming R_pitch, R_pitch_pinion, m, and x are defined in the global scope 
// OR passed into the module (but they aren't, so they must be global).

module positioned_rack_pinion(theta_step) {
    
    // 1. **CRITICAL:** Use the ternary operator for reliable conditional assignment.
    
    // Calculate trans_rel: 
    // If true, calculate rack slide; if false, trans_rel is 0 (for pinion).
    trans_rel = is_rack_tool 
            ? (-(theta_step * PI / 180) * R_pitch) // Rack slide calculation
        : 0; 
        
    // Calculate rot_rel: 
    // If true, rot_rel is 0; if false, calculate pinion rotation.
    rot_rel = is_rack_tool 
        ? 0 
        : +(theta_step) * R_pitch / R_pitch_pinion;
//    echo(rot_rel)
    // Calculate R_pitch_pinion_used: (Used for Y-translation)
    // If true, R_pitch_pinion_used is 0; otherwise, use the true value.
    R_pitch_pinion_used = is_rack_tool 
        ? 0 
        : R_pitch_pinion;

    // A. Rotate the world to unroll the gear at this cut angle (-theta_step)
    rotate([0, 0, theta_step]) 
    
    // B. Position the cutter. Note the use of R_pitch_pinion_used.
    translate([0, -((is_internal ? -R_pitch_pinion_used : R_pitch_pinion_used) + R_pitch + x * m), 0]) 

    rotate([0,beta,0])
    
    translate([trans_rel + rack_trans_offset, 0, 0]) 
    
    rotate([0, 0, is_internal ? -rot_rel : rot_rel])
    // Import the pre-calculated, un-translated STL mesh
    import(CUTTER_STL_FILENAME);
}

// --- Visualization ---
tol=0.01;

// 1. The "Machining" Process (The Gear getting cut)
color("SteelBlue")
difference() {
    // The Blank
    translate([0, 0, 0])
    difference() {
        cylinder(r = R_blank, h = gear_width, $fn = 3*60, center=true);
        if (R_in_blank > 0) {
        cylinder(r = R_in_blank, h = gear_width+tol, $fn = 3*60, center=true);
        }
    }
    // The Cumulative Cuts
    union() {
        if (current_progress_idx > 0) {
            for (i = [0 : current_progress_idx]) {
                // Map loop index 'i' to a specific angle
                step_theta =  (i / max_steps) * total_rotation;
                
                // Ensure Z-offset for a clean boolean cut
                translate([0, 0, 0]) 
                positioned_rack_pinion(step_theta);
            }
        }
    }
};

// -----------------------------------------------------
// V I S U A L I Z A T I O N   A I D S
// -----------------------------------------------------
if (SHOW_VISUALIZATIONS) {
color("Pink",0.5)
translate([0, 0, -(gear_width+0.1*m)/2])
cylinder(r = R_pitch*cos(pressure_angle), h = gear_width+0.1*m, $fn = 60);


// 2. The "Active Tool" (The Red Rack)
translate([0,0, 0]) // Move it slightly up to see it clearly on top
color("Red", 0.5) // Transparent Red
{
    // Calculate kinematics for the CURRENT moment only
    now_theta =  + current_angle;
    
    // Use the helper module for the current visualization
    positioned_rack_pinion(now_theta); // Thin slice for visualization
}
}
