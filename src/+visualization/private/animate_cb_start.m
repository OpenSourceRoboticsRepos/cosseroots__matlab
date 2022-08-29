function animate_cb_start(tmr, evnt)
%% ANIMATE_CB_START
%
% Inputs:
%
%   TMR                     Description of argument TMR
%
%   EVNT                    Description of argument EVNT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-048-29
%       * Initial release



%% Parse arguments

% ANIMATE_CB_START(TIMER, EVENT)
narginchk(2, 2);

% ANIMATE_CB_START(___)
nargoutchk(0, 0);



%% Draw model

% Number of times the task has been executed
it = 1;

% Retrieve model and state
mdl = tmr.UserData.Model;
q   = tmr.UserData.Q{it};
hax = tmr.UserData.Axes;

% Draw everything into the given axes
tmr.UserData.HP = visualization.draw(tmr.UserData.Axes, mdl, q);

% % Get limits of axes based on limits of rod's positions
% [xl, yl, zl] = find_axes_limits(yf);
% hax.XAxis.Limits = xl;
% hax.YAxis.Limits = yl;
% hax.ZAxis.Limits = zl;
hax.DataAspectRatio = [ 1 , 1 , 1 ];
% hax.PlotBoxAspectRatio = [ 1 , 1 , 1 ];

% Set axis title
hax.Title.Interpreter = 'latex';
hax.Title.String = tmr.UserData.Title(tmr.UserData.Time(it), tmr.UserData.Time(end));

% Set axes viewport to ISO
viewiso(hax);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
