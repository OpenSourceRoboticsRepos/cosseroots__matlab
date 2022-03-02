function cb_timer_update(tmr, evnt)
%% CB_TIMER_UPDATE 
%
% Inputs:
%
%   TMR                     Description of argument TMR
%
%   EVNT                    Description of argument EVNT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-16
%       * Initial release



%% Parse arguments

% CB_TIMER_UPDATE(TIMER, EVENT)
narginchk(2, 2);

% CB_TIMER_UPDATE(___)
nargoutchk(0, 0);



%% Run

try
  hf = tmr.UserData.Figure;
  hax = tmr.UserData.Axes;
  
  % If figure or axes is gone, we will stop the timer
  if ~ ( ishandle(hf) && ishandle(hax) && isvalid(hf) && isvalid(hax) )
    return
    throw(MException('COSSEROOTS:ANIMATE:ROD:FigureOrAxesMissing', 'Figure or axes are missing.'));
  end
  
  % Call the user supplied update callback(s)
  for ifun = 1:numel(tmr.UserData.UpdateFcn)
    tmr.UserData.UpdateFcn{ifun}(tmr, evnt);
  end
  
  % Update drawing
  drawnow();
  
catch me
  stop(tmr);
  
  throwAsCaller(addCause(me, MException('COSSEROOTS:ANIMATE:ROD:UpdateFailed', 'Update of animation failed at time step %i.', tmr.TasksExecuted)));
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
