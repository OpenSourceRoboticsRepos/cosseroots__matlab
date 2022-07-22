function varargout = wrench(p, F, varargin)
%% WRENCH Plot a 6D wrench
%
% WRENCH(P, F) plots wrench F at position P
%
% Inputs:
%
%   P                       3x1 vector of position of where wrench F is acting.
%                           This represents the end of the wrench arrow.
% 
%   F                       6x1 vector of wrench entries.
%
% Outputs:



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-21
% Changelog:
%   2022-07-21
%       * Initial release



%% Parse arguments

% WRENCH(P, D)
% WRENCH(P, D, Name, Value, ...)
narginchk(2, Inf);

% WRENCH(___)
% HW = WRENCH(___)
nargoutchk(0, 1);



%% Prepare arguments

% Extract axes handle, if exists
[ax, args, nargs] = axescheck(p, F, varargin{:});

% Pop position and directors off of newly found variable arguments
p = args{1};
F = args{2};
args([1,2]) = [];

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Prepare plot styles and data

% Styles of the force, the moment, and the group's tag
fstyle = pop(kwargs, 'Force', {});
mstyle = pop(kwargs, 'Moment', {});
gtag = pop(kwargs, 'Tag', 'Wrench');

% Indices of couples and forces
indC = [1,2,3];
indN = [4,5,6];

% Normalize moment and force by its respectively largest value
maxC = norm(F(indC), Inf);
maxN = norm(F(indN), Inf);
F(indC) = F(indC) ./ maxC;
F(indN) = F(indN) ./ maxN;



%% Plot

% Storage for graphics objects
hg = hggroup('Parent', ax, 'Tag', gtag);

% For temporary storage of plot objects
hp = gobjects(1, 2);

% Plot force part of wrench
hp(1) = quiver3( ...
    ax ...
  , p(1) - F(indN(1)), p(2) - F(indN(2)), p(3) - F(indN(3)) ...
  , F(indN(1)), F(indN(2)), F(indN(3)) ...
  , 'LineStyle', '-' ...
  , 'Color', color('pictonblue') ...
  , 'AutoScale', 'off' ...
  , 'AutoScaleFactor', 1.0 ...
  , 'MaxHeadSize', 0.6 ...
  , 'Tag', 'Force' ...
  , kwargs.Args{:} ...
  , fstyle{:} ...
);

% Plot moment part of wrench
hp(2) = quiver3( ...
    ax ...
  , p(1) - F(indC(1)), p(2) - F(indC(2)), p(3) - F(indC(3)) ...
  , F(indC(1)), F(indC(2)), F(indC(3)) ...
  , 'LineStyle', '-' ...
  , 'Color', color('orange') ...
  , 'AutoScale', 'off' ...
  , 'AutoScaleFactor', 1.0 ...
  , 'MaxHeadSize', 0.8 ...
  , 'Tag', 'Moment' ...
  , kwargs.Args{:} ...
  , mstyle{:} ...
);

% Set parent of all director plots to the plot group
set(hp, 'Parent', hg);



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
