function animate_timer_stop(tmr, evnt)
%% ANIMATE_TIMER_STOP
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

% ANIMATE_TIMER_STOP(TIMER, EVENT)
narginchk(2, 2);

% ANIMATE_TIMER_STOP(___)
nargoutchk(0, 1);



%% Process

% If the timer object has been deleted already, we just bail out here
if isempty(tmr)
  return
end

try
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
  throwAsCaller(addCause(me, MException('VISUALIZATIONL:ANIMATE:StopFailed', 'Stopping of animation failed.')));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
