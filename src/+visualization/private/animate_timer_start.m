function animate_timer_start(tmr, evnt)
%% ANIMATE_TIMER_START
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

% ANIMATE_TIMER_START(TIMER, EVENT)
narginchk(2, 2);

% ANIMATE_TIMER_START(___)
nargoutchk(0, 0);



%% Start

try
  % Get axes objec
  hax = tmr.UserData.Axes;
  
  % If axes is gone, we will stop the timer
  if ~ ( ishandle(hax) && isvalid(hax) )
    throw(MException('VISUALIZATION:ANIMATE:AxesMissing', 'Axes is missing.'));
  end
  
  % Make figure drawing faster by removing graphics smoothing
  hax.Parent.GraphicsSmoothing = 'off';
  
  % Call the user supplied start callback(s) (we do not rely on cellfun as we do
  % not know in what order the functions will be executed and the user might want
  % to have their callbacks executed in a particular order).
  % 
  % @see
  % http://stackoverflow.com/questions/558478/how-to-execute-multiple-statements-in-a-matlab-anonymous-function#558868
  for ifun = 1:numel(tmr.UserData.StartFcn)
    tmr.UserData.StartFcn{ifun}(tmr, evnt);
  end
  
  % Make figure visible again
  hax.Visible = 'on';
  
  % And draw figure
  drawnow();
  
catch me
  stop(tmr);
  
  throwAsCaller(addCause(me, MException('VISUALIZATION:ANIMATE:StartFailed', 'Starting of animation failed.')));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
