function animate_timer_update(tmr, evnt)
%% ANIMATE_TIMER_UPDATE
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
%   2022-08-29
%       * Initial release



%% Parse arguments

% ANIMATE_TIMER_UPDATE(TIMER, EVENT)
narginchk(2, 2);

% ANIMATE_TIMER_UPDATE(___)
nargoutchk(0, 0);



%% Run

try
  hax = tmr.UserData.Axes;
  
  % If figure or axes is gone, we will stop the timer
  if ~ ( ishandle(hax) && isvalid(hax) )
    return
  end
  
  % Call the user supplied update callback(s)
  for ifun = 1:numel(tmr.UserData.UpdateFcn)
    tmr.UserData.UpdateFcn{ifun}(tmr, evnt);
  end
  
  % Update drawing
  drawnow();
  
catch me
  stop(tmr);
  
  throwAsCaller(addCause(me, MException('VISUALIZATION:ANIMATE:UpdateFailed', 'Update of animation failed at time step %i.', tmr.TasksExecuted)));
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
