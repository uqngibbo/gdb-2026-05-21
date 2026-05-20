-- Setup run mode for Eilmer
title = "Wedge Simulations - Uranus Peak Heating"
config.axisymmetric = true

R = 1
niv=36 * R
njv=64 * R

NoseRadius = 40E-03
CapsuleRadius = 80E-03
ConeTheta = 45
Offset = 30E-03

function linearPart(x,m,c)
	return m*x + c
end

function inverseLinearPart(y,m,c)
	return (y-c)/m
end

m = math.tan(ConeTheta * math.pi / 180)
c = (math.sqrt(1+m^2)-m)*NoseRadius

Bx = ( (2*NoseRadius - 2*m*c) + math.sqrt( (2*m*c - 2*NoseRadius)^2 - 4*(1+m^2)*(c^2) ) ) / (2 * (1+m^2))
By = linearPart(Bx, m, c)

Cy = 40E-03
Cx = inverseLinearPart(Cy, m, c)

A = Vector3:new{x = 0.0, y = 0.0}
B = Vector3:new{x = Bx, y = By}
C = Vector3:new{x = Cx, y =Cy}
CircCentre = Vector3:new{x = NoseRadius, y = 0.0}
D = C + Vector3:new{x = 0.0, y = Offset}
E = A - Vector3:new{x = 0.5 * Offset, y = 0.0}

bez_p1 = E + Vector3:new{x = 0.0, y = 1*Offset}
bez_p2 = D - Vector3:new{x = 1*Offset, y = Offset}

AB = Arc:new{p0 = A, centre = CircCentre, p1 = B}
BC = Line:new{p0 = B, p1 = C}
DC = Line:new{p0 = D, p1 = C}
ED = Bezier:new{points = {E, bez_p1, bez_p2, D}}
EA = Line:new{p0 = E, p1 = A}

AB = Arc:new{p0 = A, centre = CircCentre, p1 = B}
BC = Line:new{p0 = B, p1 = C}
DC = Line:new{p0 = D, p1 = C}
ED = Bezier:new{points = {E, bez_p1, bez_p2, D}}
EA = Line:new{p0 = E, p1 = A}
AC = Polyline:new{segments = {AB,BC}}
-- Shock Fitting
d = Spline2:new{filename="inflated_shock_shape.dat"}
new_north = Line:new{p0=d(1.0), p1=C}
new_south = Line:new{p1=A, p0=d(0.0)}

surface = CoonsPatch:new{north=new_north, south=new_south, west=d, east = AC}
--surface = CoonsPatch:new{north=DC, south=EA, west=ED, east = AC}
cluster_nose = RobertsFunction:new{end0=true, end1=false, beta = 1.1}
cluster_wall = GeometricFunction:new{a=0.005, r=1.2, N = niv, reverse=true}
clusterlist = {north=cluster_wall, south=cluster_wall, east=cluster_nose, west=cluster_nose}
grid = StructuredGrid:new{psurface=surface, niv=niv, njv=njv, cfList=clusterlist}

nib = 2
njb = 4

registerFluidGridArray{grid=grid,
	nib = nib,
	njb = njb,
	fsTag='initial',
	shock_fitting='true',
	bcTags={west="inflow", north="outflow", south='symmetry', east='noslip_cold_wall'}
}



--Refinement flux_calculator, added q factor here to vary x and y bounds independently
--refine=(0.2)
--Nx = 60*refine -- Number of cells in x (grid 1)
--Ny = 60*refine -- Number of cells in y (shared by both grids)
--Nx_BL = 30*refine
--
--rbf = RobertsFunction:new{end0=true, end1=false, beta=1.5}
--rbf_BL_correction = RobertsFunction:new{end0=true, end1=false, beta=1.5}
----geom_BL = GeometricFunction:new{a=0.001, r=1.1, N=Nx_BL, reverse=true}
--geom_BL = RobertsFunction:new{end0=false, end1=true, beta=1.001}



