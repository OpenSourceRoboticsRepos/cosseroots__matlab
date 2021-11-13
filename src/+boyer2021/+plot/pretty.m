function pretty(varargin)
%% PRETTY 



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-12
% Changelog:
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

% Variable arguments parsed into structure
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
ax.DataAspectRatio = [ 1 , 1 , 1 ];
ax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];

% X-Axis
ax.XAxis.Label.Interpreter = 'latex';
ax.XAxis.Label.String = '$x / \mathrm{m}$';
ax.XAxis.Label.FontSize = 16;

% Y-Axis
ax.YAxis.Label.Interpreter = 'latex';
ax.YAxis.Label.String = '$y / \mathrm{m}$';
ax.YAxis.Label.FontSize = 16;

% Z-Axis
ax.ZAxis.Label.Interpreter = 'latex';
ax.ZAxis.Label.String = '$z / \mathrm{m}$';
ax.ZAxis.Label.FontSize = 16;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
