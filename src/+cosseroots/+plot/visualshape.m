function varargout = visualshape(rod, s, k, varargin)
%% VISUALSHAPE
%
% VISUALSHAPE(ROD, S, K)
%
% VISUALSHAPE(ROD, S, K, Name, Value, ...)
%
% VISUALSHAPE(AX, ___)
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
%   2022-03-18
%       * Add cleanup object to set axes' viewport to 3D when done plotting
%   2022-03-01
%       * Update H1 documentation
%   2022-02-11
%       * Update internal code documentation
%       * Unify code variables and remove superfluous `s`-suffix
%       * Ensure quaternions are normalized before using them
%   2022-02-01
%       * Remove argument `SOL` and enforce using only `S` and `Y` as input
%       arguments
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-09
%       * Initial release



%% Parse arguments

% VISUALSHAPE(ROD, S, K)
% VISUALSHAPE(ROD, S, K, ___)
% VISUALSHAPE(AX, ROD, S, K)
% VISUALSHAPE(AX, ROD, S, K, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, k, varargin{:});

% VISUALSHAPE(ROD, S, K)
% VISUALSHAPE(ROD, S, K, Name, Value)
if isempty(ax)
  narginchk(3, Inf);

% VISUALSHAPE(AX, ROD, S, K)
% VISUALSHAPE(AX, ROD, S, K, Name, Value)
else
  narginchk(4, Inf);
  
end

% VISUALSHAPE(___)
% HP = VISUALSHAPE(___)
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

% Extract geometric properties from solution
R = tform2rotm(state2pos(k));
r = tform2trans(state2pos(k));

% Sweep the cross section visual shape along the curve
sweepArgs = pop(kwargs, 'Sweep', {11});
[X, Y, Z] = sweep3(rod.VisualShape, r, R, sweepArgs{:});

% Surface plot of the rod's outer surface
hg = surf( ...
    ax ...
  , X, Y, Z ...
  , ones(size(Z)) ... # Color
  , 'Tag', 'VisualShape' ...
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
