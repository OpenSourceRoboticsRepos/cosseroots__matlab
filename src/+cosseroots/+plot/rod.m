function varargout = rod(rod, varargin)
%% ROD Plot a rod object for a given state
%
% ROD(R, S, Y)
%
% ROD(R, SOL)
%
% ROD(R, S, Y, Name, Value, ...)
%
% ROD(AX, ___)
%
% Inputs:
%
%   R                   Description of argument R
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

% CENTERLINE(ROD, ...)
% CENTERLINE(AX, ...)
narginchk(1, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, varargin{:});

if isempty(ax)
  % CENTERLINE(ROD)
  % CENTERLINE(ROD, Name, Value)
  narginchk(1, Inf);
  
else
  % CENTERLINE(AX, ROD)
  % CENTERLINE(AX, ROD, Name, Value)
  narginchk(2, Inf);
  
end

% CENTERLINE(___)
% HP = CENTERLINE(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

if isstruct(args{1})
  sargs = args(1);
  args(1) = [];
  
else
  sargs = args([1,2]);
  args([1,2]) = [];
  
end

% Parse variable argument list
args = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

% A group to hold all plots
hg = hggroup('Parent', ax, 'Tag', pop(args, 'Tag', 'Rod'));

%%% Centerline
% Variable arguments
cargs = pop(args, 'Centerline', {});
% Plot result
hc = cosseroots.plot.centerline(ax, rod, sargs{:}, cargs{:});

%%% Directors
% Variable arguments
dargs = pop(args, 'Directors', {});
% Plot result
hd = cosseroots.plot.directors(ax, rod, sargs{:}, dargs{:});

% Set parent of both subplots to be the group
set([hc, hd], 'Parent', hg);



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
