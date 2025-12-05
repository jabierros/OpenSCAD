use <rack_profile.scad>

// --- Parameters for the Cutter (MUST MATCH main_assembly.scad) ---
m = 1; 
width = 5+2;
z = 20; // Needs enough teeth to cover the simulation
alpha = 20;     // Literal defaults are fine

tol=10e-3;

mirror([0, 1, 0])
difference(){
// RENDER (F6) and then EXPORT as 'Rack_Cutter.stl'
// The rack starts at X=0 and extends to the right.
translate([0,0,-(width-tol)/2])
translate([-m*PI/2,-5*m+5*m-1.25*m-m,0])
cube(size = [(z)*m*PI, 4 * m+m, width-tol]);
translate([0,0,-1])
rack(
    m = m, 
    n_teeth = z, 
    width = width+2*m, 
    h_d = 4 * m, 
    alpha = alpha,
    h_a=1.5*m
);

}

