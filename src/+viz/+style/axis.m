function axis(name, varargin)
%% AXIS Beautify a single axis in a plot
%
% AXIS(NAME) makes axes NAME in the current axes beautiful.
%
% AXIS(AX, NAME) uses axes handle AX instead to make axes NAME beautiful.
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

% AXIS(NAME)
% AXIS(AX, ___)
narginchk(1, 2);

% AXIS(___)
nargoutchk(0, 0);

% Extract axes handle, if exists
[hax, args] = axescheck(name, varargin{:});
name = args{1};
args(1) = [];



%% Algorithm

% Get axis handle
ax = get(hax, [ upper(name), 'Axis' ]);
nax = numel(ax);

% Loop over all axes found in the axes (e.g., in a `YYAXIS` plot, there are two
% Y-axes)
for iax = 1:nax
  ax_ = ax(iax);
  % General
  ax_.FontSize = 12;

  % Label
  ax_.Label.Interpreter = 'latex';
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
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
