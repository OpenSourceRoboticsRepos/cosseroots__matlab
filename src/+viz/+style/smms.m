function smms(varargin)
%% SMMS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-06-06
% Changelog:
%   2023-06-06
%       * Initial release



%% Parse arguments

% SMMS()
% SMMS(AX)
narginchk(0, 1);

% SMMS(___)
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



%% Axes

% Adjust all axes
viz.style.axes(hax);

% Axes labels
hax.XAxis.Label.String = 'Horizontal $ x / \mathrm{m} $';
hax.YAxis.Label.String = 'Distal $ y / \mathrm{m} $';
hax.ZAxis.Label.String = 'Vertical $ z / \mathrm{m} $';



%% General layout

% Aspect ratio of axes
hax.DataAspectRatio = [ 1 , 1 , 1 ];

% Disable clipping so everything is visible
hax.Clipping = 'off';

% Set a nice default azimuth-elevation view angle
hax.View = [ 40 , 10 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
