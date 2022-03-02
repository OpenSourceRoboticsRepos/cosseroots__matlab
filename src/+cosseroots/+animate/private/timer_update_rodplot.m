function timer_update_rodplot(tmr, evnt)
%% TIMER_UPDATE_RODPLOT 
%
% Inputs:
%
%   TMR                     Description of argument TMR
%
%   EVNT                    Description of argument EVNT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-11
% Changelog:
%   2022-02-11
%       * Unify code variables and remove superfluous `s`-suffix
%       * Ensure quaternions are normalized before using them
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Fix function name in function declaration
%       * Fix H1 documentation
%   2021-11-16
%       * Initial release



%% Parse arguments

% TIMER_UPDATE_RODPLOT(TIMER, EVENT)
narginchk(2, 2);

% TIMER_UPDATE_RODPLOT(___)
nargoutchk(0, 0);



%% Plot rod

% Number of times the task has been executed
it = tmr.TasksExecuted;

yf = tmr.UserData.State;
rod = tmr.UserData.Rod;
idxR = tmr.UserData.Directors;
idxTP = tmr.UserData.TracePoints;
ntp = tmr.UserData.NTP;
pc = tmr.UserData.Plot_Centerline;
pt = tmr.UserData.Plot_TracePoints;
pd = tmr.UserData.Plot_Directors;

% Get current plot data
yf_ = yf(:,:,it);

% Extract position and orientation
Q = quatnormalized(yf_(0 + [1,2,3,4],:));
r = yf_(4 + [1,2,3],:);
D = permute(quat2rotm(Q), [1, 3, 2]);

% Pot rod centerline by updating the PLOT3 data
set( ...
  pc(1) ...
  , 'XData', r(1,:) ...
  , 'YData', r(2,:) ...
  , 'ZData', r(3,:) ...
);
for ipt = 1:ntp
  idxTP_ = idxTP(ipt);
  set( ...
    pt(ipt) ...
    , 'XData', [ get(pt(ipt), 'XData') , r(1,idxTP_) ] ...
    , 'YData', [ get(pt(ipt), 'YData') , r(2,idxTP_) ] ...
    , 'ZData', [ get(pt(ipt), 'ZData') , r(3,idxTP_) ] ...
  );
end
set( ...
  pt(2) ...
  , 'XData', [ get(pt(2), 'XData') , r(1,end) ] ...
  , 'YData', [ get(pt(2), 'YData') , r(2,end) ] ...
  , 'ZData', [ get(pt(2), 'ZData') , r(3,end) ] ...
);
% And plot each director by updating the QUIVER3 data
for id = 1:3
  set( ...
    pd(id) ...
    , 'XData', r(1,idxR) ...
    , 'YData', r(2,idxR) ...
    , 'ZData', r(3,idxR) ...
    , 'UData', D(1,idxR,id) ...
    , 'VData', D(2,idxR,id) ...
    , 'WData', D(3,idxR,id) ...
  );
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
