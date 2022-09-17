function varargout = centerline(rod, s, k, varargin)
%% CENTERLINE
%
% CENTERLINE(ROD, S, K)
%
% CENTERLINE(ROD, S, K, Name, Value, ...)
%
% CENTERLINE(AX, ___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   K                       Kinematic state structure with fields
%                             g       7xS
%                             eta     6xS
%                             etadot  6xS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-30
% Changelog:
%   2022-08-30
%       * Remove setting of viewport after creating plot
%   2022-05-02
%       * Change function signature to accept only a kinematic state structure
%   2022-03-20
%       * Ensure centerline has a `LineStyle` and a `Color` pre-set so it isn't
%       random when plotting multiple rods at the same time
%   2022-03-18
%       * Add cleanup object to set axes' viewport to 3D when done plotting
%   2022-03-01
%       * Update H1 documentation
%   2022-02-01
%       * Remove argument `SOL` and enforce using only `S` and `Y` as input
%       arguments
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-09
%       * Initial release



%% Parse arguments

% CENTERLINE(ROD, S, K)
% CENTERLINE(ROD, S, K, ___)
% CENTERLINE(AX, ROD, S, K)
% CENTERLINE(AX, ROD, S, K, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, k, varargin{:});

% CENTERLINE(ROD, S, K)
% CENTERLINE(ROD, S, K, Name, Value)
if isempty(ax)
  narginchk(3, Inf);
  
% CENTERLINE(AX, ROD, S, K)
% CENTERLINE(AX, ROD, S, K, Name, Value)
else
  narginchk(4, Inf);
  
end

% CENTERLINE(___)
% HP = CENTERLINE(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path and state
s = args{1};
k = args{2};
args([1,2]) = [];

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

% Homogeneous transformations along path
g = state2pos(k);

% Extract centerline coordinates
rs = tform2trans(g);

% Plot centerline
hg = plot3( ...
    ax ...
  , rs(1,:) , rs(2,:), rs(3,:) ...
  , 'LineStyle', '-' ...
  , 'Color', color('lochmara') ...
  , 'LineWidth', 4 ...
  , 'Tag', 'Centerline' ...
  , kwargs.Args{:} ...
);



%% Finalization

% Assign output(s)
if nargout > 0
  varargout{1} = hg;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
