function varargout = rod(rod, x, q, varargin)
%% ROD Plot a rod object for a given state
%
% ROD(R, X, Q)
%
% ROD(R, X, Q, Name, Value, ...)
%
% ROD(AX, ___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   X                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qdot    Ex1
%                             qddot   Ex1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-30
% Changelog:
%   2022-08-30
%       * Remove setting of viewport after creating plot
%   2022-08-22
%       * Change function declaration to accept stat structure X and joint
%       structure Q
%   2022-07-21
%       * Fix inline code comments referring to wrong function
%   2022-05-02
%       * Change function signature to accept only a kinematic state structure
%   2022-03-20
%       * Remove plotting of a world marker. This is somethign that should be
%       done in the parent script/function and not in this function
%   2022-03-18
%       * Add cleanup object to set axes' viewport to 3D when done plotting
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Add plotting of coordinate frame at world root
%   2022-02-01
%       * Remove argument `SOL` and enforce using only `S` and `Y` as input
%       arguments
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-13
%       * Initial release



%% Parse arguments

% ROD(ROD, X, Q, ___)
% ROD(AX, ROD, X, Q, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, x, q, varargin{:});

% ROD(ROD, X, Q)
% ROD(ROD, X, Q, Name, Value)
if isempty(ax)
  narginchk(3, Inf);
  
% ROD(AX, ROD, X, Q)
% ROD(AX, ROD, X, Q, Name, Value)
else
  narginchk(4, Inf);
  
end

% ROD(___)
% HP = ROD(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path and state
x = args{1};
q = args{2};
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

% Number of path coordinates
ns = pop(kwargs, 'NS', 53);
s  = linspace(0.00, 1.00, ns);

% Variable arguments
gt    = pop(kwargs, 'Tag', 'Rod');
cargs = pop(kwargs, 'Centerline', {});
dargs = pop(kwargs, 'Directors', {});
sargs = pop(kwargs, 'Shape', {});

% A group to hold all plots
hg = hggroup('Parent', ax, 'Tag', gt);

% Reconstruct shape of rod
k = cosseroots.kinematics.reconstruction(rod, 0.0, x, q, s);

% Centerline
hc = cosseroots.plot.centerline(ax, rod, s, k, kwargs.Args{:}, cargs{:});

% Shape
hs = cosseroots.plot.visualshape(ax, rod, s, k, kwargs.Args{:}, sargs{:});

% Directors
hd = cosseroots.plot.directors(ax, rod, s, k, kwargs.Args{:}, dargs{:});

% Set parent of both subplots to be the group
set([hc , hs , hd], 'Parent', hg);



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
