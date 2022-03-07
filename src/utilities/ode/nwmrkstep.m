function [u_n, udot_n, uddot_n, output] = nwmrkstep(fun, t, u, udot, uddot, options)
%% NWMRKSTEP Perform a single Newmark-Beta time step
%
% [UN, UDOTN, UDDOTN] = NWMRKSTEP(FUN, T, U, UDOT, UDDOT, OPTIONS) performs a
% single Newmark-Beta time integration step at time T given positions U,
% velocities UDOT, and accelerations UDDOT.
%
% [UN, UDOTN, UDDOTN, OUTPUT] = NWMRKSTEP(___) also returns an output structure
% with additional information about the Newmark step.
%
% Inputs:
%
%   FUN                     Description of argument FUN
% 
%   T                       Description of argument T
% 
%   U                       Description of argument U
% 
%   UDOT                    Description of argument UDOT
% 
%   UDDOT                   Description of argument UDDOT
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   U_N                     Px1 array of generalized positions at next time step
%                           T_{K + 1} = T + H.
% 
%   UDOT_N                  Vx1 array of generalized velocities at next time
%                           step T_{K + 1} = T + H.
% 
%   UDDOT_N                 Ax1 array of generalized accelerations at next time
%                           step T_{K + 1} = T + H.
% 
%   OUTPUT                  Structure with additional information about the
%                           performance of the underlying root-finding loop.
%
% See also:
%   NWMRKINT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-06
% Changelog:
%   2022-03-06
%       * Change checking of function and step tolerances using infinity-norm
%       rather than 2-norm
%   2022-03-05
%       * Change initial value of iterations to 0 (zero)
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Add `OUTPUT` output argument
%       * Introduce of use custom prediction and correction functions in
%       Newton-Raphson loop
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKSTEP(FUN, T, U, UDOT, UDOT, UDDOT, OPTIONS)
narginchk(6, 6);

% [UN, UDOTN, UDDOTN] = NWMRKSTEP(___)
% [UN, UDOTN, UDDOTN, OUTPUT] = NWMRKSTEP(___)
nargoutchk(3, 4);



%% Algorithm

% Store default solver in a persistent variable
persistent defaultSolver

if isempty(defaultSolver)
  defaultSolver = 'newton-raphson';
end

% Solve dynamcis-equilibrium using FSOLVE?
if isequal(lower(char(nwmrkget(options, 'Method', defaultSolver, 'fast'))), 'fsolve')
  [u_n, udot_n, uddot_n, output] = nwmrkfsolve(fun, t, u, udot, uddot, options);
  
% Solve dynamcis-equilibrium using simple Newton-Raphson method?
else
  [u_n, udot_n, uddot_n, output] = nwmrknewton(fun, t, u, udot, uddot, options);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
