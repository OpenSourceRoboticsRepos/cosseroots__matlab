function e = kinetic(rod, y, varargin)
%% KINETIC
%
% KINETIC(ROD, Y)
%
% KINETIC(ROD, Y, MODE)
%
% KINETIC(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Y                   Rod state as [ Q0 , R0 , Q , ETA0 , DQ ]
%
%   MODE                Description of argument MODE
%
% Outputs:
%
%   EK                  Description of argument EK



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Initial release



%% Parse arguments

narginchk(2, Inf);

nargoutchk(0, 1);



%% Algorithm

% To solve the kinetic energy, we first need the velocities of every
% cross-section of the rod i.e., we need to get the solution of ETA at every S.
% Thus, we reconstruct the rod's state for the given configuration and then
% calculate the kinetic energy
nq = rod.NQ;
[Q0, r0, q, eta0, qdot] = unbundle(y, 4, 3, nq, 6, nq);
sol = boyer2021.kinematics.reconstruction(rod, Q0, r0, q, eta0, qdot);

% Dispatch to private method
e = integrate_energy( ...
    rod ...
  , @(s, ~) ode_rhs(rod, s, sol) ...
  , 0 ...
  , varargin{:} ...
);



end


function deds = ode_rhs(rod, s, sol)
%% ODE_RHS


% Selector matrix to retrieve only linear strain components
persistent sel
if isempty(sel)
  sel = diag([ 0.0 , 0.0 , 0.0 , 1.0 , 1.0 , 1.0 ]);
end

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Evaluate velocities at current path coordinate
eta = deval(sol, s, 4 + 3 + nq + [1,2,3,4,5,6]);

% And change of velocities
deds = 0.5 .* transpose(eta) * rod.M * eta;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
