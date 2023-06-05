function beautifyaxis(name, varargin)
%% BEAUTIFYAXIS Beautify a single axis in a plot
%
% BEAUTIFYAXIS(NAME) makes axes NAME in the current axes beautiful.
%
% BEAUTIFYAXIS(AX, NAME) uses axes handle AX instead to make axes NAME
% beautiful.
%
% Inputs:
%
%   NAME                    Name of axes to make beautiful. Must be any of
%                           (case-insensitive)
%                             X
%                             Y
%                             Z



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% BEAUTIFYAXIS(NAME)
% BEAUTIFYAXIS(AX, ___)
narginchk(1, 2);

% BEAUTIFYAXIS(___)
nargoutchk(0, 0);

% Extract axes handle, if exists
[ax, args] = axescheck(name, varargin{:});
name = args{1};
args(1) = [];



%% Algorithm

% Get axis handle
ax_ = get(ax, [ upper(name), 'Axis' ]);

% General
ax_.FontSize = 12;

% Label
ax_.Label.Interpreter = 'latex';
ax_.Label.String      = ['$' , name , ' / \mathrm{m}$'];
ax_.Label.FontSize    = 12;

% Limits
axl        = [ floor(ax_.Limits(1) * 10) / 10 , ceil(ax_.Limits(2) * 10) / 10 ];
ax_.Limits = axl;

% Ticks
ax_.TickLabelInterpreter = 'latex';
ax_.TickValues           = floor(axl(1)):1.00:ceil(axl(2));
ax_.TickValuesMode       = 'auto';
ax_.MinorTick            = 'on';
ax_.MinorTickValues      = setdiff(floor(axl(1)):0.25:ceil(axl(2)), ax_.TickValues);
ax_.MinorTickValuesMode  = 'auto';

% Make axes white 
ax_.Color = 'none';


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
