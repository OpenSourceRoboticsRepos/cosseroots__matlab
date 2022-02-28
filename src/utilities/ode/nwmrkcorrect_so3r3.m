function [un, dun] = nwmrkcorrect_so3r3(u, du, ddu, ddun, options)
%% NWMRKCORRECT_SO3R3 Newmark correction step
%
% Inputs:
%
%   UK                      Description of argument UK
% 
%   DUK                     Description of argument DUK
% 
%   DDUK                    Description of argument DDUK
% 
%   PDDUK                   Description of argument PDDUK
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   PUK                     Description of argument PUK
% 
%   PDUK                    Description of argument PDUK



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKCORRECT_SO3R3(U, DU, DDU, NDDU)
% NWMRKCORRECT_SO3R3(U, DU, DDU, NDDU, OPTIONS)
narginchk(4, 5);

% [UN, DUN] = NWMRKCORRECT_SO3R3(___)
nargoutchk(2, 2);

% NWMRKCORRECT_SO3R3(U, DU, DDU, NDDU)
if nargint < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Parse Newmark integrator options
options = mergestructs(nwmrkset(), options);

% Parse options into local variables
Gamma = options.Gamma;
Beta  = options.Beta;
h = options.StepSize;
hh = h * h;

% Calculate more constants
atilde = 1 / ( Beta * hh );
btilde = Gamma / ( Beta * h );
a = Beta * hh;
b = Gamma * h;

% Split data at time step K
[Q0, r0, qe]      = unbundle(u, 4, 3, -1);
[eta0, qedot]     = unbundle(du, 6, -1);
[eta0dot, qeddot] = unbundle(ddu, 6, -1);

R0 = quat2rotm(Q0);
[O0, V0] = unbundle(eta0, 3, 3);
[O0dot, V0dot] = unbundle(eta0dot, 3, 3);
v0 = R0 * V0;
v0dot = R0 * ( V0dot + vec2skew(O0) * V0 );

% Split data at next time step K + 1
[eta0dot_n, qeddot_n] = unbundle(ddun, 6, -1);
[O0dot_n, V0dot_n] = unbundle(eta0dot_n, 3, 3);



%% Elastic coordinates

% New elastic velocities
% qedot_n = qedot + ( 1 - Gamma ) * h * qeddot + ...
%           ... % correction part
%           + Gamma * h * qeddot_n;
qedot_n = crrct_v(qedot, qeddot, qeddot_n, h, Beta, Gamma);
% New elastic positions
% qe_n    = qe + h * qedot + ( 1 / 2 - Beta ) * hh * qeddot_n + ...
%           ... % correction part
%           + Beta * hh * qeddot_n;
qe_n = crrct_p(qe, qedot, qeddot, qeddot_n, h, Beta, Gamma);



%% Rigid Coordinates

% New rotation
% theta_n = h * O0 + ( 1 / 2 - Beta ) * hh * O0dot + ...
%         ... % Correction part
%         + Beta * hh * O0dot_n;
theta_n = crrct_p(0 .* O0, O0, O0dot, O0dot_n, h, Beta, Gamma);
R0_n = R0 * expSE3(theta_n);
Q0_n = rotm2quat(R0_n);

% New tiwsts in body frame
% eta0_n = eta0 + ( 1 - Gamma ) * h * eta0dot + ...
%         + Gamma * h * eta0dot_n;
eta0_n = crrct_v(eta0, eta0dot, eta0dot_n, h, Beta, Gamma);
% New angular and linear velocity in body frame
[O0_n, V0_n] = unbundle(eta0_n, 3, 3);

% New accelerations in world frame
v0dot_n = R0_n * ( V0dot_n + vec2skew(O0_n) * V0_n);

% New position in world frame
% r0_n = r0 + h * v0 + ( 1 / 2 - Beta ) * hh * v0dot + ...
%         ... % Correction part
%         + Beta * hh * v0dot_n;
r0_n = crrct_p(r0, v0, v0dot, v0dot_n, h, Beta, Gamma);

% New generalized positions
un = [ ...
  Q0_n ; ...
  r0_n ; ...
  qe_n ; ...
];

% New generalized velocities
dun = [ ...
  eta0_n ; ...
  qedot_n ; ...
];


end


function nv = crrct_v(v, a, na, h, b, g)
%% CRRCT_V Correct velocities using Newmark update scheme
%
% NV = CRRCT_V(V, A, NA, H, BETA, GAMMA)
%
% Inputs:
%
%   V                       Nx1 array of actual velocities at time step K.
%
%   A                       Nx1 array of actual accelerations at time step K.
%
%   NA                      Nx1 array of actual accelerations at time step K+1.
%
%   H                       Step size of Newmark-Beta scheme.
%
%   BETA                    Beta parameter of Newmark-Beta scheme.
%
%   GAMMA                   Gamma parameter of Newmark-Beta scheme.
%
% Outputs:
%
%   NV                      Nx1 array of new velocities at time step K+1.



nv = v + ( 1 - g ) * h * a ...
    ... % Correction part
    + g * h * na;


end


function np = crrct_p(p, v, a, na, h, b, g)
%% CRRCT_P Correct positions using Newmark update scheme
%
% NP = CRRCT_P(P, V, A, NA, H, B, G)
%
% Inputs:
%
%   P                       Nx1 array of actual positions at time step K.
%
%   V                       Nx1 array of actual velocities at time step K.
%
%   A                       Nx1 array of actual accelerations at time step K.
%
%   NA                      Nx1 array of actual accelerations at time step K+1.
%
%   H                       Step size of Newmark-Beta scheme.
%
%   BETA                    Beta parameter of Newmark-Beta scheme.
%
%   GAMMA                   Gamma parameter of Newmark-Beta scheme.
%
% Outputs:
%
%   NP                      Nx1 array of new positions at time step K+1.



h2 = h * h;

np = p + h * v + ( 1 / 2 - b ) * h2 * a + ...
    ... % Correction part
    + b * h2 * na;


end


function g0n = crrct_g0(Q0, r0, eta0, eta0dot, nu0, nu0dot, nu0ddot)
%% C
%
% G0 = C(Q0, R0, ETA0, ETEA0DOT, NU0, NU0DOT, NU0DDOT)



% Values at current time step
[O0, V0] = unbundle(eta0, 3, 3);
[O0dot, V0dot] = unbundle(eta0dot, 3, 3);
R0 = quat2rotm(Q0);

% Values at next time step
[T0_n, r0_n] = unbundle(nu0, 3, 3);
[O0_n, v0_n] = unbundle(nu0dot, 3, 3);
[O0dot_n, v0dot_n] = unbundle(nu0ddot, 3, 3);

% Configuration at next time step
g0n = [ ...
  R0 * expSE3(T0_n) , r0_n ; ...
  zeros(1, 3)       , 1 ; ...
];

end


function eta0n = crrct_eta0(Q0, r0, eta0, eta0dot, nu0, nu0dot, nu0ddot)
%% A
%
% ETA0 = A(Q0, R0, ETA0, ETEA0DOT, NU0, NU0DOT, NU0DDOT)



% Values at current time step
[O0, V0] = unbundle(eta0, 3, 3);
[O0dot, V0dot] = unbundle(eta0dot, 3, 3);
R0 = quat2rotm(Q0);

% Values at next time step
[T0_n, r0_n] = unbundle(nu0, 3, 3);
[O0_n, v0_n] = unbundle(nu0dot, 3, 3);
[O0dot_n, v0dot_n] = unbundle(nu0ddot, 3, 3);
R0_n = R0 * expSO3(T0_n);
R0_nT = transpose(R0_n);

% Twists at next time step in body frame
eta0n = [ ...
  O0_n ; ...
  transpose(R0_n) * v0_n ; ...
];


end


function eta0dotn = crrct_eta0dot(Q0, r0, eta0, eta0dot, nu0, nu0dot, nu0ddot)
%% B
%
% ETA0DOT = B(Q0, R0, ETA0, ETEA0DOT, NU0, NU0DOT, NU0DDOT)



% Values at current time step
[O0, V0] = unbundle(eta0, 3, 3);
[O0dot, V0dot] = unbundle(eta0dot, 3, 3);
R0 = quat2rotm(Q0);

% Values at next time step
[T0_n, r0_n] = unbundle(nu0, 3, 3);
[O0_n, v0_n] = unbundle(nu0dot, 3, 3);
[O0dot_n, v0dot_n] = unbundle(nu0ddot, 3, 3);
R0_n = R0 * expSO3(T0_n);
R0_nT = transpose(R0_n);

% Twist velocities at next time step in body frame
eta0dotn = [ ...
  O0dot_n ; ...
  R0_nT *  v0dot_n + vec2skew( R0_nT * v0_n ) * O0_n ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
