function varargout = rod(rod, s, y, varargin)
%% ROD Plot a rod object for a given state
%
% ROD(R, S, Y)
%
% ROD(R, S, Y, Name, Value, ...)
%
% ROD(AX, ___)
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

% CENTERLINE(ROD, S, Y, ___)
% CENTERLINE(AX, ROD, S, Y, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, y, varargin{:});

% CENTERLINE(ROD, S, Y)
% CENTERLINE(ROD, S, Y, Name, Value)
if isempty(ax)
  narginchk(3, Inf);
  
% CENTERLINE(AX, ROD, S, Y)
% CENTERLINE(AX, ROD, S, Y, Name, Value)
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

% Variable arguments
gt = pop(kwargs, 'Tag', 'Rod');
cargs = pop(kwargs, 'Centerline', {});
dargs = pop(kwargs, 'Directors', {});
wargs = pop(kwargs, 'World', {});

% A group to hold all plots
hg = hggroup('Parent', ax, 'Tag', gt);

% Centerline
hc = cosseroots.plot.centerline(ax, rod, s, y, kwargs.Args{:}, cargs{:});

% Directors
hd = cosseroots.plot.directors(ax, rod, s, y, kwargs.Args{:}, dargs{:});

% World root marker
hr = cosseroots.plot.frame(ax, zeros(3, 1), eye(3, 3), kwargs.Args{:}, wargs{:}, 'Directors', {'LineWidth', 3});

% Set parent of both subplots to be the group
set([hc, hd, hr], 'Parent', hg);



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
