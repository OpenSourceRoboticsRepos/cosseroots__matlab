function varargout = directors(rod, varargin)
%% DIRECTORS
%
% DIRECTORS(ROD, SOL)
%
% DIRECTORS(ROD, S, Y)
%
% DIRECTORS(AX, ___)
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

% DIRECTORS(ROD, ...)
% DIRECTORS(AX, ...)
narginchk(1, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, varargin{:});

if isempty(ax)
  % DIRECTORS(ROD)
  % DIRECTORS(ROD, Name, Value)
  narginchk(1, Inf);
else
  % DIRECTORS(AX, ROD)
  % DIRECTORS(AX, ROD, Name, Value)
  narginchk(2, Inf);
end

% DIRECTORS(___)
% HP = DIRECTORS(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

if isstruct(args{1})
  s = linspace(0.0, 1.0, 11);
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

Qs = y(0 + [1,2,3,4],:);
rs = y(4 + [1,2,3],:);
Rs = quat2rotm(Qs);
% dirns = permute(Rs, [1, 3, 2]);

% Number of directors
nd = size(rs, 2);

% Group all directors into here
hg = hggroup('Parent', ax, 'Tag', 'Directors');

% For temporary storage of plot objects
hp = gobjects(1, nd);

% Plot directors
for id = nd:-1:1
  hp(id) = cosseroots.plot.frame( ...
      ax ...
    , rs(:,id) ...
    , Rs(:,:,id) ...
    , 'Tag', sprintf('Frame%d', id) ...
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
