// rack_profile.scad
// Module defining a cutting rack tool profile based on a standard module (m)

module rack(
    m, // Module (REQUIRED: no default, must be specified)
    n_teeth, // Number of teeth (REQUIRED)
    width, // Extrusion depth (REQUIRED)
    h_d, // Deep dedendum (REQUIRED)
    
// Optional Parameters (set to undef to detect if user omitted them)
    alpha = 20,     // Literal defaults are fine
    h_a = undef,    // Dependent default
    h_f = undef,    // Dependent default
    c   = undef     // Dependent default
)
{
   
// If h_a is undefined (user didn't provide it), calculate normalized value.
    // Otherwise, use the user's provided value.
    _h_a = is_undef(h_a) ? 1.00 * m : h_a;
    
    _h_f = is_undef(h_f) ? 1.25 * m : h_f;
    
    _c   = is_undef(c)   ? 0.25 * m : c;

p = PI*m;               
rho_f=_c/(1-sin(alpha));

P_a_sym=[0,_h_a]; //A_s
P_d_sym=[0,-h_d];//D_s
P_d_sym2=[p/2,-h_d];//D_s2
P_p_f=[p/4,0]; //P_f
P_a_f=P_p_f+[0,_h_a]-[_h_a*tan(alpha),0];
P_c_f=P_p_f-[0,_h_f-_c]+[(_h_f-_c)*tan(alpha),0];
P_f_f=P_p_f-[0,_h_f]+[p/4,0];

tol=1.e-4;

module half_teeth_polygon() {
    polygon(points = [
        P_d_sym,
        P_a_sym,
        P_a_f,
        P_p_f,
        P_c_f,
        P_f_f+[tol,0],
        P_d_sym2+[tol,0]
    ]);
}

module half_teeth(){
difference(){
half_teeth_polygon();
translate(P_c_f+[rho_f*cos(alpha),rho_f*sin(alpha),0])
circle(rho_f,$fn=30);
translate(P_c_f+[rho_f*cos(alpha),rho_f*sin(alpha),0])
rotate([180,0,0])
square(rho_f);
}
}

translate([0,0,-width/2])
linear_extrude(height = width)
union(){
for (i = [1 : n_teeth]) {
translate([(i-1)*p,0,0])
union(){
half_teeth();
rotate([0,180,0])
half_teeth();
}
}
}

}