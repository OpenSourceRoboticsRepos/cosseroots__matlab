function animate_cb_start(tmr, ax)
%% ANIMATE_CB_START
%
% Inputs:
%
%   TMR                     Description of argument TMR
%
%   EVNT                    Description of argument EVNT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-31
% Changelog:
%   2022-08-31
%       * Change function declaration to `(TMR, AX)`
%   2022-048-29
%       * Initial release



%% Parse arguments

% ANIMATE_CB_START(TIMER, AX)
narginchk(2, 2);

% ANIMATE_CB_START(___)
nargoutchk(0, 0);



%% Draw model

% Number of times the task has been executed
it = 1;

% Retrieve model and state
mdl = ax.UserData.Model;
q   = ax.UserData.Q{it};
t   = ax.UserData.Time(it);

% Draw everything into the given axes
visualization.redraw(mdl, tmr.UserData.HP, t, q);

% Set axis title
ax.Title.Interpreter = 'latex';
ax.Title.String = tmr.UserData.Title(tmr.UserData.TStart + (it - 1) * tmr.Period, tmr.UserData.TEnd);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
