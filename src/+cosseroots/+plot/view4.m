function varargout = view4(rod, s, k, varargin)
%% VIEW4 Plot rod in a 4-viewport figure
%
% VIEW4(ROD, S, K) uses path coordinate S and state Y instead of solution object
% SOL.
%
% VIEW4(FIG, ___) plots into figure identified by FIG instead of a new figure.
%
% VIEW4(ROD, ___, Name, Value) passes additional plot options down for
% centerline, directors down to respective plot command.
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Change function signature to accept only a kinematic state structure
%   2022-03-01
%       * Update H1 documentation
%   2022-02-01
%       * Remove argument `SOL` and enforce using only `S` and `Y` as input
%       arguments
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-13
%       * Initial release



%% Parse arguments

% VIEW4(ROD, S, K)
% VIEW4(ROD, S, K, ___)
% VIEW4(AX, ROD, S, K)
% VIEW4(AX, ROD, S, K, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[hf, args, nargs] = figcheck(rod, s, k, varargin{:});

% VIEW4(ROD, S, K)
% VIEW4(ROD, S, K, Name, Value)
if isempty(hf)
  narginchk(3, Inf);

% VIEW4(FIG, ROD, S, K)
% VIEW4(FIG, ROD, S, K, Name, Value)
else
  narginchk(4, Inf);
  
end

% VIEW4(___)
% HP = VIEW4(___)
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
if isempty(hf)
  hf = gcf();
end



%% Plot

% Set up a 2x2 tiled layout to display all viewports
ht = tiledlayout(hf, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');
isoargs = pop(kwargs, 'ISO', {});
targs = pop(kwargs, 'Top', {});
largs = pop(kwargs, 'Front', {});
fargs = pop(kwargs, 'Top', {});

% Plot center-line: ISO view
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, s, k, kwargs.Args{:}, isoargs{:});
viewiso(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'ISO view';

% Plot center-line: top view
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, s, k, kwargs.Args{:}, targs{:});
viewtop(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'Top view';

% Plot center-line: left view
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, s, k, kwargs.Args{:}, largs{:});
viewleft(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'Left view';

% Plot center-line: front view
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, s, k, kwargs.Args{:}, fargs{:});
viewfront(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'Front view';



%% Finalization

% Assign output(s)
if nargout > 0
  varargout{1} = hf;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
