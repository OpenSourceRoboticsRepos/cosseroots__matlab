function animate_timer_update(tmr, evnt, ax)
%% ANIMATE_TIMER_UPDATE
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

% ANIMATE_TIMER_UPDATE(TIMER, EVNT, AX)
narginchk(3, 3);

% ANIMATE_TIMER_UPDATE(___)
nargoutchk(0, 0);



%% Run

% Call the user supplied update callback(s)
for ifun = 1:tmr.UserData.NUpdateFcn
  tmr.UserData.UpdateFcn{ifun}(tmr, ax);
end

% Update drawing
drawnow('limitrate');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
