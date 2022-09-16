function varargout = directors(rod, s, k, varargin)
%% DIRECTORS
%
% DIRECTORS(ROD, S, K)
%
% DIRECTORS(ROD, S, K, Name, Value, ...)
%
% DIRECTORS(AX, ___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   K                       Kinematic state structure with fields
%                             g       7xS
%                             eta     6xS
%                             etadot  6xS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-30
% Changelog:
%   2022-08-30
%       * Remove setting of viewport after creating plot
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

% DIRECTORS(ROD, S, K, ___)
% DIRECTORS(AX, ROD, S, K, ___)
narginchk(3, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, k, varargin{:});

% DIRECTORS(ROD, S, K)
% DIRECTORS(ROD, S, K, Name, Value)
if isempty(ax)
  narginchk(3, Inf);
  
% DIRECTORS(AX, ROD, S, K)
% DIRECTORS(AX, ROD, S, K, Name, Value)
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
k = args{2};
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



%% Plot

% Homogeneous transformations along path
g = state2pos(k);

% Count path coordinates
ns = size(g, 2);

% Extract geometric properties from state
R = tform2rotm(g);
r = tform2trans(g);

% Number of directors
nd   = pop(kwargs, 'NDirectors', 7);
idxD = fix(linspace(1, ns, nd));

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
    , kwargs.Args{:} ...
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
