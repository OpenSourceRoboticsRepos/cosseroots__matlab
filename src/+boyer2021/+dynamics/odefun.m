function dxdt = odefun(rod, t, x, Qad)
%% ODEFUN 
%
% ODEFUN(ROD, T, X, QAD)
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
% Date: 2021-10-21
% Changelog:
%   2021-10-21
%       * Initial release



%% Do your code magic here

% Number of states of positions
ny = 4 + 3 + rod.NQ;

% Split state into position and velocity components
y = x(1:ny);
ydot = x((ny + 1):end);

% Position of reference frame
g0 = y([1,2,3,4, 5,6,7]);
% r0 = g0([5,6,7]);
Q0 = g0([1,2,3,4]);
% Position of generalized strain parameters
q = y((7 + 1):end);

% Twist of reference frame
eta0 = ydot([1,2,3,4,5,6]);
% Velocities of generalized strain parameters
qdot = ydot((6 + 1):end);

% Vector of generalized external acceleration forces
F0Qa = [ ...
  zeros(6, 1) ; ...
  Qad ; ...
];

% Call the inverse NE algorithm to calculate matrices of the system
[FcQc, FvQv, M] = boyer2021.dynamics.ine(rod, q, qdot, g0, eta0);

% Calculate change of positions
dpdt = [ ...
  1.0 / 2.0 * quatmul([0; eta0([1;2;3])], Q0) ; ...
  quat2rotm(Q0) * eta0([4;5;6]) ; ...
  qdot ; ...
];

% Calculate change of velocities
dvdt = M \ ( ...
    F0Qa + ...
  - FcQc + ...
  - FvQv + ...
  - cat( ...
        1 ...
      , zeros(6, 1) ...
      , rod.Kee * q + ...
        + rod.Dee * qdot ...
    ) ...
);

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
