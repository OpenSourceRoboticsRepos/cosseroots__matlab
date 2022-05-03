function [t, xk, xe, output] = nwmrkint(fun, tspan, xk0, xe0, options)
%% NWMRKINT
%
% [T, XK, XE] = NWMRKINT(FUN, TSPAN, XK0, XE0)
%
% [T, XK, XE] = NWMRKINT(FUN, TSPAN, XK0, XE0, OPTIONS)
%
% [T, XK, XE, OUTPUT] = NWMRKINT(___)
%
% Inputs:
%
%   FUN                     Description of argument FUN
% 
%   TSPAN                   Description of argument TSPAN
%
%   XK0
%
%   XE0
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   T                       Description of argument T
% 
%   XK
%
%   XE
% 
%   OUTPUT                  Description of argument OUTPUT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-04
%       * Initial release



%% Parse arguments

% NWMRKINT(FUN, TSPAN, XK0, XE0)
% NWMRKINT(FUN, TSPAN, XK0, XE0, OPTIONS)
narginchk(4, 5);

% [T, XK, XE, OUTPUT] = NWMRKINT(___)
nargoutchk(3, 4);

% NWMRKINT(FUN, TSPAN, XK0, XE0)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Convert initial state of rod into initial state of Newmark-Beta integrator
[u0, udot0, uddot0] = cosseroots.ode.nwmrkprepare(xk0, xe0, options);

% Newmark-Beta integration
[t, u, udot, uddot, output] = nwmrkint(fun, tspan, u0, udot0, uddot0, options);

% And convert solution of Newmark-Beta integration into rod state
[xk, xe] = cosseroots.ode.nwmrkfinalize(u, udot, uddot, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
