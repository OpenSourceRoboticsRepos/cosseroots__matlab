function animate_timer_stop(tmr, evnt, ax)
%% ANIMATE_TIMER_STOP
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
%       * Add argument `AX`
%   2022-08-29
%       * Initial release



%% Parse arguments

% ANIMATE_TIMER_STOP(TIMER, EVNT, AX)
narginchk(3, 3);

% ANIMATE_TIMER_STOP(___)
nargoutchk(0, 1);



%% Process

% Call the user supplied end/stop callbacks
for ifun = 1:tmr.UserData.NStopFcn
  tmr.UserData.StopFcn{ifun}(tmr, ax);
end

% Update figure
drawnow();


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
