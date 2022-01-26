function varargout = centerline(rod, varargin)
%% CENTERLINE
%
% CENTERLINE(ROD, SOL)
%
% CENTERLINE(ROD, S, Y)
%
% CENTERLINE(AX, ___)
%
% Inputs:
%
%   ROD                 Description of argument ROD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-09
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
  s = linspace(0.0, 1.0, 101);
  y = deval(args{1}, s);
  args(1) = [];
  
else
  s = args{1};
  y = args{2};
  args([1,2]) = [];
  
end



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

% Centerline corodinates extracted
rs = y(4 + [1,2,3],:);

% Plot centerline
hg = plot3( ...
    ax ...
  , rs(1,:) , rs(2,:), rs(3,:) ...
  , 'LineWidth', 4 ...
  , 'Tag', 'Centerline' ...
  , args{:} ...
);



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
