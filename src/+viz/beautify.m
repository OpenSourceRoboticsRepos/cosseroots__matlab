function beautify(varargin)
%% BEAUTIFY Make a 3D plot beautiful
%
% BEAUTIFY() makes the current axes look beautiful i.e., adds axes labels,
% adjusts aspect ratios, etc.
%
% BEAUTIFY(AX) makes axes AX beautiful.
%
% Inputs:
%
%   AX                      Axes handle of axes to make pretty.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Move from `COSSEROOTS.PLOT` into `VIZ` package
%   2022-08-23
%       * Deduplicate code by sub-functioning repeated code
%   2022-07-22
%       * Add changing axes' viewport if it isn't the default 3D viewport
%   2022-04-11
%       * Use `textinterpreters` to set all text interpreters
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-16
%       * Add defaults for axis title
%       * Change default axis label font size to 12
%       * Add axis label interpreter
%   2021-11-12
%       * Initial release



%% Parse arguments

% BEAUTIFY()
% BEAUTIFY(Name, Value)
% BEAUTIFY(AX, ___)
narginchk(0, Inf);
% BEAUTIFY(___)
nargoutchk(0, 0);

% Extract axes handle, if exists
[ax, args] = axescheck(varargin{:});

% % Parse variable argument list
% kwargs = KWArgs(args{:});



%% Prepare axis

% Get correct axes handle
if isempty(ax)
  ax = gca();
end

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');
hf = ancestor(ax, 'figure');



%% General layout

% Set all text interpreters to be the same
textinterpreters(ax, 'latex');

% Aspect ratio of axes
ax.DataAspectRatio    = [ 1 , 1 , 1 ];

% Axis title defaults
ax.Title.Interpreter = 'latex';
ax.Title.FontSize = 16;

% Color to white of both axes and figure
ax.Color = [ 1 , 1 , 1 ];
hf.Color = [ 1 , 1 , 1 ];

% Disable clipping so everything is visible
ax.Clipping = 'off';



%% XYZ-Axis styles

% X
viz.beautifyaxis(ax, 'x');

% Y
viz.beautifyaxis(ax, 'y');

% Z
viz.beautifyaxis(ax, 'z');



%% Grids and Boxes

% Axes box
ax.Box = 'off';

% Major grid
ax.XGrid = 'off';
ax.YGrid = 'off';
ax.ZGrid = 'off';

% Minor grid style
ax.XMinorGrid = 'off';
ax.YMinorGrid = 'off';
ax.ZMinorGrid = 'off';



%% 3D Visualization Stuff

% Create a camera light
hc = camlight(ax, 'right');
% Attach an event listener to the axes to always move the camera light with
% the camera
addlistener(ax, 'View', 'PostSet', @(src, evt) camlight(hc, 'right'));
addlistener(ax, 'CameraPosition', 'PostSet', @(src, evt) camlight(hc, 'right'));

% Set `SHINY` material for PATCH and SURFACE objects
hp = findobj(ax, 'type', 'patch');
hs = findobj(ax, 'type', 'surface');
material(hp, 'shiny');
material(hs, 'shiny');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
