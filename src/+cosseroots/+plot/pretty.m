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
% Date: 2022-08-23
% Changelog:
%   2022-08-23
%       * Deduplicate code by sub-functioning repeated code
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



%% General layout

% Set all text interpreters to be the same
textinterpreters(ax, 'latex');

% Aspect ratio of axes
ax.DataAspectRatio    = [ 1 , 1 , 1 ];
% ax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];

% Axis title defaults
ax.Title.Interpreter = 'latex';
ax.Title.FontSize = 16;



%% XYZ-Axes styles

% X
pretty_singleaxis('x', ax.XAxis);

% Y
pretty_singleaxis('y', ax.YAxis);

% Z
pretty_singleaxis('z', ax.ZAxis);



%% Grids

% Major grid
ax.XGrid = 'on';
ax.YGrid = 'on';
ax.ZGrid = 'on';
ax.GridColor = [ 85 , 85 , 85 ] ./ 255;
ax.GridLineStyle = '-';

% Minor grid style
ax.XMinorGrid = 'on';
ax.YMinorGrid = 'on';
ax.ZMinorGrid = 'on';
ax.MinorGridColor = [ 170 , 170 , 170 ] ./ 255;
ax.MinorGridLineStyle = ':';


end


function pretty_singleaxis(name, ax)
%% PRETTY_SINGLEAXIS


% Get axis name


% General
ax.FontSize = 12;

% Label
% ax.Label.Interpreter = 'latex';
ax.Label.String      = ['$' , name , ' / \mathrm{m}$'];
ax.Label.FontSize    = 12;

% Limits
axl       = [ floor(ax.Limits(1) * 10) / 10 , ceil(ax.Limits(2) * 10) / 10 ];
ax.Limits = axl;

% Ticks
% ax.TickLabelInterpreter = 'latex';
ax.TickValues           = axl(1):1.0:axl(2);
ax.MinorTick            = 'on';
ax.MinorTickValues      = setdiff(axl(1):0.25:axl(2), ax.TickValues);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
