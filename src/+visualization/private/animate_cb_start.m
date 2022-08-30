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
t   = tmr.UserData.Time(it);
hax = tmr.UserData.Axes;

% Draw everything into the given axes
visualization.redraw(mdl, tmr.UserData.HP, t, q);

% Set axis title
hax.Title.Interpreter = 'latex';
hax.Title.String = tmr.UserData.Title(t, tmr.UserData.Time(end));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
