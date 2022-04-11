function timer_start_figure(tmr, evnt)
%% TIMER_START_FIGURE 
%
% Inputs:
%
%   TMR                     Description of argument TMR
%
%   EVNT                    Description of argument EVNT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-11
% Changelog:
%   2022-04-11
%       * Fix callback creating elapsed time title
%   2022-04-07
%       * Add title to axes displaying elapsed time and total time
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-16
%       * Initial release



%% Parse arguments

% TIMER_START_FIGURE(TIMER, EVENT)
narginchk(2, 2);

% TIMER_START_FIGURE(___)
nargoutchk(0, 0);



%% Process

% Number of times the task has been executed
it = 1;

% Retrieve rod object and state per frame
yf = tmr.UserData.State;
ntp = tmr.UserData.NTP;
hf = tmr.UserData.Figure;

% Make figure drawing faster by removing graphics smoothing
hf.GraphicsSmoothing = 'off';

% New axes object
hax = axes('Parent', hf);
tmr.UserData.Axes = hax;

% Append plots to the axis
hax.NextPlot = 'add';

% Set up plot objects: centerline and 3 directors
pc = plot3( ...
    hax ...
  , NaN, NaN, NaN ...
  , 'LineWidth', 4 ...
  , 'Tag', 'Centerline' ...
);
pt = gobjects(ntp, 1);
for ipt = 1:ntp
  pt(ipt) = plot3( ...
      hax ...
    , NaN, NaN, NaN ...
    , 'LineWidth', 2 ...
    , 'Tag', sprintf('Trace%d', ipt) ...
  );
end

pd = gobjects(1, 3);
for id = 1:3
  pd(id) = quiver3( ... # Directors along axis ID
      hax ...
    , NaN, NaN, NaN ...
    , NaN, NaN, NaN ...
    , 'Color', evec3(id) ...
    , 'LineStyle', '-' ...
    , 'LineWidth', 2 ...
    , 'AutoScale', 'off' ...
    , 'Tag', sprintf('Frame%d', id) ...
  );
end

% Get limits of axes based on limits of rod's positions
[xl, yl, zl] = find_axes_limits(yf);
hax.XAxis.Limits = xl;
hax.YAxis.Limits = yl;
hax.ZAxis.Limits = zl;
hax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];
hax.DataAspectRatio = [ 1 , 1 , 1 ];

% Set axis title
hax.Title.Interpreter = 'latex';
hax.Title.String = tmr.UserData.Title(tmr.UserData.Time(it), tmr.UserData.Time(end));

% Set axes viewport to ISO
viewiso(hax);

% Release axis
hax.NextPlot = 'replacechildren';

% Push all plot handles into the timer's user data
tmr.UserData.Plot_Centerline = pc;
tmr.UserData.Plot_TracePoints = pt;
tmr.UserData.Plot_Directors = pd;


end


function [x, y, z] = find_axes_limits(data3d)
%% FIND_AXES_LIMITS
%
% [X, Y, Z] = FIND_AXES_LIMITS(DATA3D)



% Find minima and maxima in the data
axmin = min(min(data3d(4 + [1,2,3],:,:), [], 3), [], 2);
axmax = max(max(data3d(4 + [1,2,3],:,:), [], 3), [], 2);

% Extract limits of X, Y, and Z axis
axlim = [ axmin , axmax ];
x = axlim(1,:);
y = axlim(2,:);
z = axlim(3,:);

% Correction of axis limits to ensure increasing values with 10% enlarged limits
x = correct_axis_limits(x);
y = correct_axis_limits(y);
z = correct_axis_limits(z);


end


function l = correct_axis_limits(l)
%% CORRECT_AXIS_LIMITS
%
% L = CORRECT_AXIS_LIMITS(L)



if isclose(l(1), l(2))
  l = [ -1.00 , +1.00 ];
end

% Mid-point
m = ( l(1) + l(2) ) / 2.0;
% Span in both directions
dl = ( l(2) - l(1) ) / 2.0;

% Set axis limits to be 5% longer along each direction (positive and negative)
l = m + [ -1.05 , +1.05 ] * dl + [ -1.00 , +1.00 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
