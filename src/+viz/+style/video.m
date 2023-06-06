function video(varargin)
%% VIDEO



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-06-06
% Changelog:
%   2023-06-06
%       * Initial release



%% Parse arguments

% VIDEO()
% VIDEO(AX)
narginchk(0, 1);

% VIDEO(___)
nargoutchk(0, 0);

% Split axes from all arguments
[hax, args] = axescheck(varargin{:});



%% Prepare axis

% Get correct axes handle
if isempty(hax)
  hax = gca();
end

% Check old hold status and make sure we are adding to the axes
if ~ishold(hax)
  coRelease = onCleanup(@() hold(hax, 'off'));
end
hold(hax, 'on');
% Get parent figure
hf = ancestor(hax, 'figure');



%% General layout

% By default, take the SMMS style
viz.style.smms(hax);

% Adjust all axes
viz.style.axes(hax);

% Aspect ratio of axes
hax.DataAspectRatio = [ 1 , 1 , 1 ];

% Color to white of both axes and figure
hax.Color = [ 1 , 1 , 1 ];
hf.Color  = [ 1 , 1 , 1 ];

% Disable clipping so everything is visible
hax.Clipping = 'off';

% Perspective viewing and a given azimuth/elevation
hax.Projection = 'perspective';
hax.View = [ 40 , 10 ];



%% Axes, Grid, and Boxes

% All axes without color
hax.XAxis.Color = 'none';
hax.YAxis.Color = 'none';
hax.ZAxis.Color = 'none';

% Axes box
hax.Box = 'off';

% Major grid
hax.XGrid = 'off';
hax.YGrid = 'off';
hax.ZGrid = 'off';

% Minor grid style
hax.XMinorGrid = 'off';
hax.YMinorGrid = 'off';
hax.ZMinorGrid = 'off';



%% 3D Visualization Stuff

% Remove all edge colors from PATCH and SURF objects
set( ...
    findobj(hax, '-property', 'EdgeColor') ...
  , 'EdgeColor' , 'none' ...
);

% Create a camera light
hc = camlight(hax, 'right');
% Attach an event listener to the axes to always move the camera light with
% the camera
addlistener(hax, 'View', 'PostSet', @(src, evt) camlight(hc, 'right'));
addlistener(hax, 'CameraPosition', 'PostSet', @(src, evt) camlight(hc, 'right'));

% Set `SHINY` material for PATCH and SURFACE objects
hp = findobj(hax, 'type', 'patch');
hs = findobj(hax, 'type', 'surface');
material(hp, 'shiny');
material(hs, 'shiny');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
