use <rack_profile.scad>

// --- Parameters for the Cutter (MUST MATCH main_assembly.scad) ---
m = 1; 
width = 7;
z = 50; // Needs enough teeth to cover the simulation
alpha = 20;     // Literal defaults are fine
h_a=1.25;
h_f = undef;    
c   = undef;

// RENDER (F6) and then EXPORT as 'Rack_Cutter.stl'
// The rack starts at X=0 and extends to the right.
rack(
    m = m, 
    n_teeth = z, 
    width = width, 
    h_d = 4 * m, 
    alpha = alpha,
    h_a = h_a,    
    h_f = h_f,    
    c   = c    
);

