function varargout = shape(rod, varargin)
%% SHAPE
%
% SHAPE(ROD, SOL)
%
% SHAPE(ROD, S, Y)
%
% SHAPE(AX, ___)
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

% SHAPE(ROD, ...)
% SHAPE(AX, ...)
narginchk(1, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, varargin{:});

if isempty(ax)
  % SHAPE(ROD)
  % SHAPE(ROD, Name, Value)
  narginchk(1, Inf);
else
  % SHAPE(AX, ROD)
  % SHAPE(AX, ROD, Name, Value)
  narginchk(2, Inf);
end

% SHAPE(___)
% HP = SHAPE(___)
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

% Keyword arguments
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

Qs = y(0 + [1,2,3,4],:);
rs = y(4 + [1,2,3],:);
Rs = quat2rotm(Qs);

% Sweep the cross section shape along the curve
sweepArgs = pop(kwargs, 'Sweep', {11});
[X, Y, Z] = sweep3(rod.CrossSection, rs, Rs, sweepArgs{:});

% Surface plot of the rod's outer surface
hg = surf( ...
    ax ...
  , X, Y, Z ...
  , ones(size(Z)) ... # Color
  , 'Tag', 'Shape' ...
  , kwargs.Args{:} ...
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
