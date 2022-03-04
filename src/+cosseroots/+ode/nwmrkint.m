function [t, g0, qe, eta0, qedot, eta0dot, qeddot, output] = nwmrkint(fun, tspan, g00, qe0, eta00, qedot0, eta0dot0, qeddot0, options)
%% NWMRKINT
%
% [T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OUTPUT] = NWMRKINT(FUN, TSPAN, G00,
% QE0, ETA00, QEDOT0, ETA0DOT0, QEDDOT0, OPTIONS)
%
% Inputs:
%
%   FUN                     Description of argument FUN
% 
%   TSPAN                   Description of argument TSPAN
% 
%   G00                     Description of argument G00
% 
%   QE0                     Description of argument QE0
% 
%   ETA00                   Description of argument ETA00
% 
%   QEDOT0                  Description of argument QEDOT0
% 
%   ETA0DOT0                Description of argument ETA0DOT0
% 
%   QEDDOT0                 Description of argument QEDDOT0
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   T                       Description of argument T
% 
%   G0                      Description of argument G0
% 
%   QE                      Description of argument QE
% 
%   ETA0                    Description of argument ETA0
% 
%   QEDOT                   Description of argument QEDOT
% 
%   ETA0DOT                 Description of argument ETA0DOT
% 
%   QEDDOT                  Description of argument QEDDOT
% 
%   OUTPUT                  Description of argument OUTPUT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-04
% Changelog:
%   2022-03-04
%       * Initial release



%% Parse arguments

% NWMRKINT(FUN, TSPAN, G00, QE0, ETA00, QEDOT0, ETA0DOT0, QEDDOT0)
% NWMRKINT(FUN, TSPAN, G00, QE0, ETA00, QEDOT0, ETA0DOT0, QEDDOT0, OPTIONS)
narginchk(8, 9);

% [T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OUTPUT] = NWMRKINT(___)
nargoutchk(7, 8);

% NWMRKINT(FUN, TSPAN, G00, QE0, ETA00, QEDOT0, ETA0DOT0, QEDDOT0)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Convert initial state of rod into initial state of Newmark-Beta integrator
[u0, udot0, uddot0] = cosseroots.ode.nwmrkprepare(g00, qe0, eta00, qedot0, eta0dot0, qeddot0, options);

% Newmark-Beta integration
[t, u, udot, uddot, output] = nwmrkint(fun, tspan, u0, udot0, uddot0, options);

% And convert solution of Newmark-Beta integration into rod state
[g0, qe, eta0, qedot, eta0dot, qeddot] = cosseroots.ode.nwmrkfinalize(u, udot, uddot, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
