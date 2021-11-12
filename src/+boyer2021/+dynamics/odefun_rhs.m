function dxdt = odefun_rhs(rod, t, y, Qad)
%% ODEFUN_RHS 
%
% DYDT = ODEFUN_RHS(ROD, T, X, QAD)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   X                   State vector defined as X = [Q0, R0, Q, Eta0, Qdot]
%
%   QAD                 Description of argument QAD
%
% Outputs:
%
%   DXDT                Description of argument DXDT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-15
% Changelog:
%   2021-11-15
%     * Replace `QUATMUL` with `QUATMAT` in time-reconstruction equation
%   2021-11-12
%     * Rename to `ODEFUN_RHS` and calculate only right-hand side of ODE i.e.,
%     not including the mass matrix
%   2021-10-21
%     * Initial release



%% Do your code magic here

% Number of states of positions
nq = 4 + 3 + rod.NQ;

% Split state into position and velocity components
x    = y(1:nq);
xdot = y((nq + 1):end);

% Position of reference frame
g0 = x([1,2,3,4, 5,6,7]);
Q0 = g0([1,2,3,4]);
R0 = quat2rotm(Q0);
% r0 = g0([5,6,7]);
% Position of generalized strain parameters
q = x((7 + 1):end);

% Twist of reference frame
eta0 = xdot([1,2,3,4,5,6]);
% Velocities of generalized strain parameters
qdot = xdot((6 + 1):end);

% 6x1 vector of zeros for faster calculation
z6 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];

% Vector of generalized external acceleration forces
F0Qa = [ ...
  z6 ; ...
  Qad ; ...
];

% Call the inverse NE algorithm to calculate matrices of the system
[FcQc, FvQv] = boyer2021.dynamics.ine(rod, q, qdot, g0, eta0);

% Extract angular and linear velocity of the reference cross-section frame
O = eta0([1,2,3]);
V = eta0([4,5,6]);

% Change of positions including the time-reconstruction equation
dpdt = [ ...
  1.0 / 2.0 * quatmat([0; O]) * Q0 ; ...
  R0 * V ; ...
  qdot ; ...
];

% Calculate internal dynamics of generalized coordinates
F0Qq = [ ...
  z6 ; ...
  rod.Kee * q + ...
    + rod.Dee * qdot ; ...
];

% Calculate change of velocities
dvdt = F0Qa + ...
      - FcQc + ...
      - FvQv + ...
      - F0Qq;

% Build vector of all changes of state
dxdt = [ ...
  dpdt ; ...
  dvdt ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
