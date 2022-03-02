function [un, udotn, uddotn] = nwmrkcorrect_so3r3(up, udotp, uddotp, du, options)
%% NWMRKCORRECT_SO3R3 Newmark-Beta correction step in SO3 x R3
%
% [UN, UDOTN, UDDOTN] = NWMRKCORRECT_SO3R3(UP, UDOTP, UDDOTP, DU, OPTIONS)
% calculates corrected solutions UN, UDOTN, UDDOTN for a Newmark-Beta step given
% change of solutions DU. This algorithm respects the properties of SO3 by
% assuming UP([1,2,3,4]) to be the predicted quaternions and an incremental
% update between quaternions of DU([1,2,3]), which is the convected relative
% (incremental) rotation.
%
% Inputs:
%
%   UP                      Nx1 array of predicted positions at time t_{k + 1}.
%
%   UDOTP                   Nx1 array of predicted velocities at time t_{k + 1}.
%
%   UDDOTP                  Nx1 array of predicted accelerations at time t_{k + 1}.
%
%   UDDOTN                  Nx1 array of accelerations at time t_{k + 1}.
%
%   OPTIONS                 Structure of Newmark-Beta integrator parameters.
%
% Outputs:
%
%   UN                      Nx1 array of corrected positions at time t_{k + 1}.
%
%   UDOTN                   Nx1 array of corrected velocities at time t_{k + 1}.
%
%   UDDOTN                  Nx1 array of corrected accelerations at time t_{k + 1}.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKCORRECT_SO3R3(U, DU, DDU, NDDU, OPTIONS)
narginchk(5, 5);

% [UN, UDOTN, UDDOTN] = NWMRKCORRECT_SO3R3(___)
nargoutchk(3, 3);



%% Algorithm

% Extract parametrization of Newmark-Beta scheme from options structure
b = odeget(options, 'Beta', 1 / 6, 'fast');
g = odeget(options, 'Gamma', 1 / 2, 'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

% % Calculate more constants
% atilde = 1 / ( b * h2 );
% btilde = g / ( b * h );
% % a = b * h2;
% % b = g * h;

% Split data at time step K
[Q0_p, r0_p, qe_p]     = unbundle(up, 4, 3, -1);
[eta0_p,     qedot_p]  = unbundle(udotp, 6, -1);
[eta0dot_p,  qeddot_p] = unbundle(uddotp, 6, -1);

% Current rotation matrix
R0_p = quat2rotm(Q0_p);
[O0_p,    V0_p]    = unbundle(eta0_p, 3, 3);
[O0dot_p, V0dot_p] = unbundle(eta0dot_p, 3, 3);

% Split Newmark-Beta increment into rigid and elastics
[deta0, dqe] = unbundle(du, 6, -1);

% Split increment of twists into angular and linear increments
[dT0, dV0] = unbundle(deta0, 3, 3);

% Obtain the predicted convected relative (incremental) rotation THETA_P from
% the predicted angular velocities and angular accelerations
T0_p = nwmrkinterp([ 0.0 ; 0.0 ; 0.0], O0_p, O0dot_p, zeros(3, 1), options);

% With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
% of the convected relative rotation and the associated angular velocities and
% accelerations.
[T0_n, O0_n, O0dot_n] = nwmrkcorrect(T0_p, O0_p, O0dot_p, dT0, options);
% T0_n = T0_p + b * h2 * dT0;

% % Corrected angular velocities and accelerations
% O0_n    = O0_p    + g * h * dT0;
% O0dot_n = O0dot_p +         dT0;

% Corrected rotation matrix and its associated quaternion
R0_n  = R0_p * expSO3(T0_n);
R0t_n = transpose(R0_n);
Q0_n  = rotm2quat(R0_n);

% Predicted velocities and accelerations in world frame
v0_p    = R0_p * V0_p;
v0dot_p = R0_p * ( V0dot_p + vec2skew(O0_p) * V0_p );

% Corrected linear positions, velocities, and accelerations in world frame
r0_n    = r0_p    + b * h2 * dV0;
v0_n    = v0_p    + g * h *  dV0;
v0dot_n = v0dot_p +          dV0;

% Corrected linear components in body frame
V0_n    = R0t_n * v0_n;
V0dot_n = R0t_n * v0dot_n - vec2skew(O0_n) * V0_n;

% Build twists and twist velocities
eta0_n    = [ O0_n    ; V0_n    ];
eta0dot_n = [ O0dot_n ; V0dot_n ];

% Elastic coordinates prediction
[qe_n, qedot_n, qeddot_n] = nwmrkcorrect(qe_p, qedot_p, qeddot_p, dqe, options);

% Bundle rigid coordinates with elastic coordinates
un     = bundle(Q0_n, r0_n, qe_n);
udotn  = bundle(eta0_n,     qedot_n);
uddotn = bundle(eta0dot_n,  qeddot_n);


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
