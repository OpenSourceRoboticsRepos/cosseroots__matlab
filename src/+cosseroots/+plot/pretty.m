function pretty(varargin)
%% PRETTY Make a 3D plot of a rod pretty
%
% PRETTY() makes the current axes look pretty i.e., adds axes labels, adjusts
% aspect ratios, etc.
%
% PRETTY(AX) makes axes AX pretty
%
% Inputs:
%
%   AX                      Axes handle of axes to make pretty.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-22
% Changelog:
%   2022-07-22
%       * Add changing axes' viewport if it isn't the default 3D viewport
%   2022-04-11
%       * Use `textinterpreters` to set all text interpreters
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-16
%       * Add defaults for axis title
%       * Change default axis label font size to 12
%       * Add axis label interpreter
%   2021-11-12
%       * Initial release



%% Parse arguments

% PRETTY()
% PRETTY(Name, Value)
% PRETTY(AX, ___)
narginchk(0, Inf);
% PRETTY(___)
nargoutchk(0, 0);



%% Prepare axis

% Extract axes handle, if exists
[ax, args, nargs] = axescheck(varargin{:});

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
if isempty(ax)
  ax = gca();
end

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Prettify axis

% Aspect ratio of axes
ax.DataAspectRatio    = [ 1 , 1 , 1 ];
ax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];

% Axis title defaults
ax.Title.Interpreter = 'latex';
ax.Title.FontSize = 16;

% X-Axis
ax.XAxis.Label.Interpreter = 'latex';
ax.XAxis.Label.String = '$x / \mathrm{m}$';
ax.XAxis.Label.FontSize = 12;
ax.XAxis.TickLabelInterpreter = 'latex';
ax.XAxis.FontSize = 12;

% Y-Axis
ax.YAxis.Label.Interpreter = 'latex';
ax.YAxis.Label.String = '$y / \mathrm{m}$';
ax.YAxis.Label.FontSize = 12;
ax.YAxis.TickLabelInterpreter = 'latex';
ax.YAxis.FontSize = 12;

% Z-Axis
ax.ZAxis.Label.Interpreter = 'latex';
ax.ZAxis.Label.String = '$z / \mathrm{m}$';
ax.ZAxis.Label.FontSize = 12;
ax.ZAxis.TickLabelInterpreter = 'latex';
ax.ZAxis.FontSize = 12;

% Set all text interpreters to be the same
textinterpreters(ax, 'latex');

% Set axis' viewport if it hasn't been set before
if ~all(ax.View == [ -37.5 , +30.0 ])
  ax.View = [ 142.5 , +30.0 ];
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
