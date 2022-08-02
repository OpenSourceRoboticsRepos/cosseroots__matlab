function varargout = strains(rod, s, xe, varargin)
%% STRAINS Plot rod strains
%
% STRAINS(ROD, S, XE) plots strains recovered from strain coordinates XE over
% path coordinate S.
%
% STRAINS(AX, ___) plots into the given axis object
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   XE                      Joint state structure with fields
%                             q       ExS
%                             qd      ExS
%                             qddot   ExS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Change function signature to accept only a joint state structure
%   2022-04-11
%       * Use `textinterpreters` to set all text interpreters
%       * Ensure label/legend interpreter is set before typesetting LaTeX
%       labels/legends
%   2022-03-01
%       * Update H1 documentation
%   2022-02-01
%       * Code cleanup
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-13
%       * Initial release



%% Parse arguments

% STRAINS(ROD, ...)
% STRAINS(AX, ...)
narginchk(1, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(rod, s, xe, varargin{:});

% STRAINS(ROD, S, QE)
% STRAINS(ROD, S, QE, Name, Value)
if isempty(ax)
  narginchk(3, Inf);

% STRAINS(AX, ROD, S, QE)
% STRAINS(AX, ROD, S, QE, Name, Value)
else
  narginchk(4, Inf);
  
end

% STRAINS(___)
% HP = STRAINS(___)
nargoutchk(0, 1);



%% Prepare arguments

% Get rod object
rod = args{1};
args(1) = [];

% Extract argument of path and state
s = args{1};
xe = args{2};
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

% Calculate strains
xi = cosseroots.kinematics.strains(rod, s, xe.q);

% Indices for markers of plots
idxM = fix(linspace(1, numel(s), 11));

% Popping arguments off of the list of variable arguments
gt = pop(kwargs, 'Tag', 'Strains');
kargs = pop(kwargs, 'Angular', {});
gargs = pop(kwargs, 'Linear', {});

% A plot group
hg = hggroup('Parent', ax, 'Tag', gt);

% Array of graphics objects to hold plot objects
hxi = gobjects(3,2);

% Angular strains
yyaxis(ax, 'left');
ax.LineStyleOrder = {'-', '-', '-'};
for ix = 1:3
  hxi(ix,1) = plot( ...
      ax ...
    , s, xi(0 + ix,:) ...
    , 'Color', evec3(ix) ...
    , 'LineWidth', 2 ...
    , 'LineStyle', '-' ...
    , 'Marker', 'O' ...
    , 'MarkerSize', 8 ...
    , 'MarkerIndices', idxM ...
    , 'Tag', sprintf('Angular%d', ix) ...
    , kargs{:} ...
  );
end

% Linear strains
yyaxis(ax, 'right');
for ix = 1:3
  hxi(ix,2) = plot( ...
    ax ...
    , s, xi(3 + ix,:) ...
    , 'Color', evec3(ix) ...
    , 'LineWidth', 2 ...
    , 'LineStyle', '--' ...
    , 'Marker', 'x' ...
    , 'MarkerSize', 8 ...
    , 'MarkerIndices', idxM ...
    , 'Tag', sprintf('Linear%d', ix) ...
    , gargs{:} ...
  );
end

hxi = hxi(:);

% Set parent for both plot objects to be the hg-group
set(hxi, 'Parent', hg);



%% Finalization

% Adjust x-axis
ax.XAxis.Label.Interpreter = 'latex';
ax.XAxis.Label.String = '$X / \mathrm{m}$';
ax.XAxis.Label.FontSize = 18;
ax.XAxis.TickLabelInterpreter = 'latex';
ax.XAxis.Limits = [ 0.0 , 1.0 ];
ax.XAxis.TickLabels = arrayfun(@(xt) sprintf(ax.XAxis.TickLabelFormat, xt * rod.Length), ax.XAxis.TickValues, 'UniformOutput', false);

% Adjust left y-axis
ax.YAxis(1).Color = [ 0.0 , 0.0 , 0.0 ];
ax.YAxis(1).Label.Interpreter = 'latex';
ax.YAxis(1).Label.String = '$K / \left( \cdot \right)$';
ax.YAxis(1).Label.FontSize = 18;
ax.YAxis(1).Limits = [ -1.05 , +1.05 ] * max(abs(ax.YAxis(1).Limits));
ax.YAxis(1).TickLabelInterpreter = 'latex';

% Adjust right y-axis
ax.YAxis(2).Color = [ 0.0 , 0.0 , 0.0 ];
ax.YAxis(2).Label.Interpreter = 'latex';
ax.YAxis(2).Label.String = '$\Gamma / \left( \cdot \right)$';
ax.YAxis(2).Label.FontSize = 18;
ax.YAxis(2).Limits = [ -1.05 , +1.05 ] * max(abs(ax.YAxis(2).Limits));
ax.YAxis(2).TickLabelInterpreter = 'latex';

% Axis title
ax.Title.Interpreter = 'latex';
ax.Title.String = 'Strains';

% Add a legend
legend(hxi);
ax.Legend.Interpreter = 'latex';
ax.Legend.Location = 'south';
ax.Legend.Orientation = 'horizontal';
ax.Legend.NumColumns = 3;
ax.Legend.String = { ...
    '$K_{1}$', '$K_{2}$', '$K_{3}$' ...
  , '$\Gamma_{1}$', '$\Gamma_{2}$', '$\Gamma_{3}$' ...
};

% Set all text interpreters to be the same
% textinterpreters(ax, 'latex');



%% Outputs

% H = STRAINS(___)
if nargout > 0
  varargout{1} = hg;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
