function test_geometry_draw()
%% TEST_GEOMETRY_DRAW



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Initial release



%% Parse arguments



%% Algorithm

% Setup random number generator
s = rng();
coRng = onCleanup(@() rng(s));
rng(123, 'twister');

% Create geometry objects
vss = { ...
    visualization.shape.Cuboid.cube(0.5) ...
  , visualization.shape.Cuboid.unit() ...
  , visualization.shape.Cuboid(3.0, 2.0, 1.0) ...
  , visualization.shape.CylindricalTube.cylinder(0.5, 1) ...
  , visualization.shape.CylindricalTube.unit() ...
  , visualization.shape.CylindricalTube(0.2, 0.8, 1.0) ...
  , visualization.shape.Ellipse.circle(0.5) ...
  , visualization.shape.Ellipse.unit() ...
  , visualization.shape.Ellipse(1.0, 2.0) ...
  , visualization.shape.Ellipsoid.sphere(0.5) ...
  , visualization.shape.Ellipsoid.unit()...
  , visualization.shape.Ellipsoid(1.0, 2.0, 3.0) ...
  , visualization.shape.Plate.square(0.5) ...
  , visualization.shape.Plate.unit() ...
  , visualization.shape.Plate(1.0, 2.0) ...
  , visualization.shape.PointMass() ...
};

% Position at which to draw geometry
g = tformunit();

% Loop over all geometries
for ig = 1:numel(vss)
  % Get visual shape
  vs = vss{ig};
  
  % Random planar transformation
  if isa(vs, 'visualization.shape.PlanarShape')
    R = hslice(rotz(randbnd([ -pi , +pi ], 1)), [ 1 , 2 ], [ 1 , 2 ]);
    p = randbnd([ -2 , +2 ], 2, 1);
  
  % Random spatial transformation
  else
    R = quat2rotm(quatrand());
    p = randbnd([ -2 , +2 ], 3, 1);
    
  end
  
  % New axes object
  hf  = figure();
  hax = axes('Parent', hf);
  hax.DataAspectRatio = [ 1 , 1 , 1 ];
  hax.Title.String = class(vs);
  
  % Draw joint
  draw(hax, vs, p, R);
  hax.Title.String = class(vs);
  cosseroots.plot.pretty();
  if isa(vs, 'visualization.shape.PlanarShape')
    viewtop();
  else
    viewiso();
  end
  
  drawnow();
  
end

drawnow();



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
