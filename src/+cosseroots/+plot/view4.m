function varargout = view4(rod, varargin)
%% VIEW4 Plot rod in a 4-viewport figure
%
% VIEW4(ROD, SOL) plots the rod with state solution SOL into a (new) figure in a
% 4-viewport layout.
%
% VIEW4(ROD, S, Y) uses path coordinate S and state Y instead of solution object
% SOL.
%
% VIEW4(FIG, ___) plots into figure identified by FIG instead of a new figure.
%
% VIEW4(ROD, ___, Name, Value) passes additional plot options down for
% centerline, directors down to respective plot command.
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   Y                   Description of argument Y
%
%   SOL                 Description of argument SOL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-13
%       * Initial release



%% Parse arguments

% VIEW4(ROD, ...)
% VIEW4(AX, ...)
narginchk(1, Inf);

% Get axes handle, if exists
[hf, args, nargs] = figcheck(rod, varargin{:});

if isempty(hf)
  % VIEW4(ROD)
  % VIEW4(ROD, Name, Value)
  narginchk(1, Inf);
  
else
  % VIEW4(FIG, ROD)
  % VIEW4(FIG, ROD, Name, Value)
  narginchk(2, Inf);
  
end

% VIEW4(___)
% HP = VIEW4(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path/state or solution
if isstruct(args{1})
  sargs = args(1);
  args(1) = [];
  
else
  sargs = args([1,2]);
  args([1,2]) = [];
  
end

args = KWArgs(args{:});



%% Prepare axis

% New axis object
if isempty(hf)
  hf = gcf();
end



%% Plot

% Set up a 2x2 tiled layout to display all viewports
ht = tiledlayout(hf, 2, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

% Plot center-line: ISO view
isoargs = pop(args, 'ISO', {});
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, sargs{:}, isoargs{:});
viewiso(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'ISO view';

% Plot center-line: top view
targs = pop(args, 'Top', {});
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, sargs{:}, targs{:});
viewtop(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'Top view';

% Plot center-line: left view
largs = pop(args, 'Front', {});
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, sargs{:}, largs{:});
viewleft(hax);
cosseroots.plot.pretty(hax);
hax.Title.String = 'Left view';

% Plot center-line: front view
fargs = pop(args, 'Top', {});
hax = nexttile(ht);
cosseroots.plot.rod(hax, rod, sargs{:}, fargs{:});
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
