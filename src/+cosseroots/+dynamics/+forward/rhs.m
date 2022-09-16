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
%                             X = [ Q0 , R0, Q ],
%                           and
%                             XDOT = [ ETA0 , QDOT ].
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-11
%       * Initial release



%% Parse arguments

% RHS(ROD, T, Y, P)
narginchk(4, 4);

% RHS(___)
% DYDT = RHS(___)
nargoutchk(0, 1);



%% Algorithm

% Number of states of elastic coordinates
nq = rod.NQ;

% Split ODE state into its position and velocity components
[g0, q_, eta0, qdot_] = unbundle(y, 7, nq, 6, nq);

% Create state structures for kinematic and joint variables
k = makestate('kinematics', g0, eta0);
q = makestate('joint', q_, qdot_);

% Extract angular and linear velocity of the reference cross-section frame
[O0, V0] = unbundle(k.eta, 3, 3);

% Calculate quaternion multiplication matrix of angular velocity
[~, A] = quatmat([ 0 ; O0 ]);

% Build vector of integrator-chain and dynamics ODE
dydt = [ ...
  ... % ODE of velocities
  0.5 * A * tform2quat(state2pos(k)) ; ...
  tform2rotm(state2pos(k)) * V0 ; ...
  qdot_ ; ...
  .... % ODE of accelerations
  cosseroots.ode.dynamics.rhs(rod, t, k, q, p) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
