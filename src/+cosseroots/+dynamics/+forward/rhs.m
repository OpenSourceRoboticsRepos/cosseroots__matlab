function dydt = rhs(rod, t, y, p)%#codegen
%% RHS Calculate the right-hand side of the 1-st order forward dynamics ODE
%
% DYDT = RHS(ROD, T, Y, P)
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   T                       Current time of time.
% 
%   Y                       State vector of forward dynamics Y = [ X , XDOT ]
%                           where
%                             X = [ Q0 , R0, QE ],
%                           and
%                             XDOT = [ ETA0 , QEDOT ].
% 
%   P                       Additional parameters (tip forces and generalized
%                           internal actuation forces) defined as
%                           P = [ F0 , F1 , QAD ].
%
% Outputs:
%
%   DYDT                    Change of state in 1-storder forward dynamics ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% RHS(ROD, T, Y, P)
narginchk(4, 4);

% RHS(___)
% DYDT = RHS(___)
nargoutchk(0, 1);



%% Algorithm

% Number of states of positions
nqe = rod.NQe;

% Split state into position and velocity components
[x, xdot] = unbundle(y, 4 + 3 + nqe, 3 + 3 + nqe);

% Position of reference frame and generalized strain parameters
[Q0, r0, qe] = unbundle(x, 4, 3, nqe);
g0 = tform(Q0, r0);
R0 = tform2rotm(Q0);

% Split parameter vector into external forces and generalized accutation forces
[F1, Qad] = unbundle(p, 6, -1);

% Twist of reference frame and generalized strain rates
[eta0, qedot] = unbundle(xdot, 6, nqe);

% Extract angular and linear velocity of the reference cross-section frame
[O0, V0] = unbundle(eta0, 3, 3);

% Calculate quaternion multiplication matrix of angular velocity
[~, A] = quatmat([0; O0]);

% Build vector of integrator-chain and dynamics ODE
dydt = [ ...
  ... % ODE of velocities
  0.5 * A * Q0 ; ...
  R0 * V0 ; ...
  qedot ; ...
  .... % ODE of accelerations
  cosseroots.ode.dynamics.rhs(rod, t, g0, qe, eta0, qedot, F1) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
