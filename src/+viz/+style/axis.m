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
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% AXIS(NAME)
% AXIS(AX, ___)
narginchk(1, 2);

% AXIS(___)
nargoutchk(0, 0);

hax = [];
if nargin > 1 && isa(name, 'matlab.graphics.axis.Axes')
  hax = name;
  name = varargin{1};
  varargin(1) = [];
end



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

  % Ticks
  ax_.TickLabelInterpreter = 'latex';
  ax_.TickValuesMode       = 'auto';
  ax_.MinorTick            = 'on';
  ax_.MinorTickValuesMode  = 'auto';
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
