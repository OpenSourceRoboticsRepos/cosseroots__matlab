function varargout = directors(rod, s, y, varargin)
%% DIRECTORS
%
% DIRECTORS(ROD, S, Y)
%
% DIRECTORS(ROD, S, Y, Name, Value, ...)
%
% DIRECTORS(AX, ___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       13xN array or 19xN array of rod's state.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-20
% Changelog:
%   2022-03-20
%       * Add `UserData` to each frame indicating its path index. This is useful
%       if a user wants to update the plot later on and wants to know at which
%       path coordinate the frame was plotted.
%   2022-03-18
%       * Add cleanup object to set axes' viewport to 3D when done plotting
%   2022-03-01
%       * Update H1 documentation
%   2022-02-11
%       * Update internal code documentation
%       * Ensure quaternions are normalized before using them
%   2022-02-01
%       * Remove argument `SOL` and enforce using only `S` and `Y` as input
%       arguments
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-09
%       * Initial release



%% Parse arguments

% DIRECTORS(ROD, S, Y, ___)
% DIRECTORS(AX, ROD, S, Y, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, y, varargin{:});

% DIRECTORS(ROD, S, Y)
% DIRECTORS(ROD, S, Y, Name, Value)
if isempty(ax)
  narginchk(3, Inf);
  
% DIRECTORS(AX, ROD, S, Y)
% DIRECTORS(AX, ROD, S, Y, Name, Value)
else
  narginchk(4, Inf);
  
end

% DIRECTORS(___)
% HP = DIRECTORS(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path and state
s = args{1};
y = args{2};
args([1,2]) = [];

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coView    = onCleanup(@() view(ax, 3));
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Plot

% Extract geometric properties from state
Q = quatnormalized(y(0 + [1,2,3,4],:));
r = y(4 + [1,2,3],:);
R = quat2rotm(Q);

% Number of directors
nd = min(pop(kwargs, 'NDirectors', 7), size(R, 3));
idxD = fix(linspace(1, size(R, 3), nd));

% Group all directors into here
hg = hggroup('Parent', ax, 'Tag', 'Directors');

% For temporary storage of plot objects
hp = gobjects(1, nd);

% Plot directors
for id = 1:nd
  hp(id) = cosseroots.plot.frame( ...
      ax ...
    , r(:,idxD(id)) ...
    , R(:,:,idxD(id)) ...
    , 'Tag', sprintf('Frame%d', id) ...
    , 'UserData', struct('indPath', idxD(id)) ...
  );
end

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
