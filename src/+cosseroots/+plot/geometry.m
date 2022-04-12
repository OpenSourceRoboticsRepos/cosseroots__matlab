function varargout = geometry(rod, s, y, varargin)
%% GEOMETRY
%
% GEOMETRY(ROD, S, Y)
%
% GEOMETRY(ROD, S, Y, Name, Value, ...)
%
% GEOMETRY(AX, ___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       13xN array or 19xN array of rod's state.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-18
% Changelog:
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

% GEOMETRY(ROD, S, Y)
% GEOMETRY(ROD, S, Y, ___)
% GEOMETRY(AX, ROD, S, Y)
% GEOMETRY(AX, ROD, S, Y, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, y, varargin{:});

% GEOMETRY(ROD, S, Y)
% GEOMETRY(ROD, S, Y, Name, Value)
if isempty(ax)
  narginchk(3, Inf);

% GEOMETRY(AX, ROD, S, Y)
% GEOMETRY(AX, ROD, S, Y, Name, Value)
else
  narginchk(4, Inf);
  
end

% GEOMETRY(___)
% HP = GEOMETRY(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path and state
s = args{1};
y = args{2};
args([1,2]) = [];

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coView    = onCleanup(@() view(ax, 3));
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

% Extract geometric properties from solution
Q = quatnormalized(y(0 + [1,2,3,4],:));
r = y(4 + [1,2,3],:);
R = quat2rotm(Q);

% Sweep the cross section geometry along the curve
sweepArgs = pop(kwargs, 'Sweep', {11});
[X, Y, Z] = sweep3(rod.Geometry, r, R, sweepArgs{:});

% Surface plot of the rod's outer surface
hg = surf( ...
    ax ...
  , X, Y, Z ...
  , ones(size(Z)) ... # Color
  , 'Tag', 'Geometry' ...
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
