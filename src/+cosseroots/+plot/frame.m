function varargout = frame(p, D, varargin)
%% FRAME 
%
% FRAME(P)
%
% FRAME(P, D)
%
% FRAME(___, Name, Value)
%
% FRAME(AX, ___)
%
% Inputs:
%
%   P                       3x1 array defining the global position of the frame.
%
%   D                       3xN array of frame directors at P.
%
%   AX                      Axes object to plot into.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-21
% Changelog:
%   2022-07-21
%       * Code cleanup
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Add support for passing optional styles as Name/Value pair to adjust
%       styling of center tag and directors
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-12
%       * Initial release



%% Parse arguments

% FRAME()
% FRAME(P)
% FRAME(P, D)
% FRAME(P, D, Name, Value, ...)
narginchk(0, Inf);

% FRAME(___)
% HF = FRAME(___)
nargoutchk(0, 1);

% FRAME()
% FRAME([], ___)
if nargin < 1 || isempty(p)
  p = [ 0.0 ; 0.0 ; 0.0 ];
  
end

% FRAME(P)
% FRAME(P, [], ___)
if nargin < 2 || isempty(D)
  D = [ ...
      [ 1.0 ; 0.0 ; 0.0 ] ...   # d1
    , [ 0.0 ; 1.0 ; 0.0 ] ...   # d2
    , [ 0.0 ; 0.0 ; 1.0 ] ...   # d3
  ];

end



%% Prepare arguments

% Extract axes handle, if exists
[ax, args, nargs] = axescheck(p, D, varargin{:});

% Pop position and directors off of newly found variable arguments
p = args{1};
D = args{2};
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

% Number of directors to plot
nd = size(D, 2);



%% Prepare plot arguments

cstyle = pop(kwargs, 'Center', {});
dstyle = cell(1, nd);
for id = 1:nd
  dstyle{id} = pop(kwargs, sprintf('Director%d', id), {});
end
dstyles = pop(kwargs, 'Directors', {});
gtag = pop(kwargs, 'Tag', 'Frame');

% Scale directors to a nicer size (they don't have to be 1m long)
scaleD = pop(kwargs, 'Scale', 0.40);
D = scaleD * D;



%% Plot

% Storage for graphics objects
hg = hggroup('Parent', ax, 'Tag', gtag);

% For temporary storage of plot objects
hp = gobjects(1, 4);

% Plot center of coordinate axis
hp(1) = plot3( ...
  ax ...
  , p(1), p(2), p(3) ...
  , 'Marker', 'o' ...
  , 'MarkerEdgeColor', [ 0.0 , 0.0 , 0.0 ] ...
  , 'MarkerFaceColor', [ 0.0 , 0.0 , 0.0 ] ...
  , 'MarkerSize', 8 ...
  , 'Tag', 'Origin' ...
  , kwargs.Args{:} ...
  , cstyle{:} ...
);

% Plot all directors
for id = nd:-1:1
  dstyle_ = dstyle{id};
  hp(id +1) = quiver3( ...
      ax ...
    , p(1), p(2), p(3) ...
    , D(1,id), D(2,id), D(3,id) ...
    , 'Color', evec3(id) ...
    , 'LineStyle', '-' ...
    , 'LineWidth', 2 ...
    , 'AutoScale', 'off' ...
    , 'Tag', sprintf('Director%d', id) ...
    , kwargs.Args{:} ...
    , dstyles{:} ...
    , dstyle_{:} ...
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
