function cb_timer_stop(tmr, evnt)
%% CB_TIMER_STOP 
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

% CB_TIMER_STOP(TIMER, EVENT)
narginchk(2, 2);

% CB_TIMER_STOP(___)
nargoutchk(0, 1);



%% Process

% If the timer object has been deleted already, we just bail out here
if isempty(tmr)
  return
end

try
  hf = tmr.UserData.Figure;
  
  % If figure or axes is gone, there's nothing more to do
  if ~ ( ishandle(hf) && isvalid(hf) )
    return
  end
  
  hax = tmr.UserData.Axes;
  if ~ ( ishandle(hax) && isvalid(hax) )
    return
  end
  
  % Call the user supplied end/stop callbacks
  for ifun = 1:numel(tmr.UserData.StopFcn)
    tmr.UserData.StopFcn{ifun}(tmr, evnt);
  end

  % Update figure
  drawnow('limitrate');

  % Let go off our axes
  hax.NextPlot = 'replacechildren';
  
catch me
  throwAsCaller(addCause(me, MException('COSSEROOTS:ANIMATE:ROD:StopFailed', 'Stopping of animation failed.')));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
