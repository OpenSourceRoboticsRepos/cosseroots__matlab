function pathseries(varargin)
%% PATHSERIES



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-06-06
% Changelog:
%   2023-06-06
%       * Initial release



%% Parse arguments

% PATHSERIES()
% PATHSERIES(AX)
narginchk(0, 1);

% PATHSERIES(___)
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



%% Algorithm

% Style all axes
viz.style.axes(hax);

% Set X-Axis label
hax.XAxis.Label.String = 'Path $\xi / \mathrm{m}$';


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
