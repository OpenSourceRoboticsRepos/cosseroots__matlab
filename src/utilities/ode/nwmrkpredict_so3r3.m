function [up, udotp, uddotp] = nwmrkpredict_so3r3(u, udot, uddot, options)
%% NWMRKPREDICT_SO3R3 Newmark-Beta prediction step in SO3 x R3
%
% [UP, UDOTP, UDDOTP] = NWMRKPREDICT_SO3R3(U, UDOT, UDDOT) predicts next
% generalized positions UP, generalized velocities UDOTP, and generalized
% accelerations UDDOTP based on current generalized positions U, generalized
% velocities UDOT, and generalized accelerations UDDOT.
%
% NWMRKPREDICT_SO3R3(___, OPTIONS) uses non-default options structure OPTIONS
% for parametrization of Newmark-Beta scheme.
%
% Inputs:
%
%   U                       Nx1 array of current generalized positions.
% 
%   UDOT                    Nx1 array of current generalized velocities.
% 
%   UDDOT                   Nx1 array of current generalized accelerations.
% 
%   OPTIONS                 Structure of parameters for Newmark-Beta
%                           intergrator.
%
% Outputs:
%
%   UP                      Nx1 array of predicted generalized positions.
% 
%   UDOTP                   Nx1 array of predicted generalized velocities.
% 
%   UDDOTP                  Nx1 array of predicted generalized accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Fix bugs in implementation
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKPREDICT_SO3R3(U, UDOT, UDDOT, OPTIONS)
narginchk(4, 4);

% [UP, UDOTP, UDDOTP] = NWMRKPREDICT_SO3R3(___)
nargoutchk(3, 3);



%% Algorithm

% % Extract parametrization of Newmark-Beta scheme from options structure
% b = odeget(options, 'Beta', 1 / 6, 'fast');
% g = odeget(options, 'Gamma', 1 / 2, 'fast');
% h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
% h2 = h * h;

% Unbundle solutions into its components
[Q0, r0,  qe]     = unbundle(u, 4, 3, -1);
[eta0,    qedot]  = unbundle(udot, 6, -1);
[eta0dot, qeddot] = unbundle(uddot, 6, -1);

% Rotation matrix of root cross-section
R0 = quat2rotm(Q0);

% Split twists into linear and angular components
[O0,    V0]    = unbundle(eta0, 3, 3);
[O0dot, V0dot] = unbundle(eta0dot, 3, 3);

% Prediction angular components using standard Newmark-Beta interpolation,
% however, with a zero-initial position for the angular position
O0dot_p = zeros(3, 1);
[T0_p, O0_p] = nwmrkinterp(zeros(3, 1), O0, O0dot, O0dot_p, options);

% Predict next rotation matrix and the respective Quaternion
R0_p = R0 * expSO3(T0_p);
R0t_p = transpose(R0_p);
Q0_p = rotm2quat(R0_p);

% Linear velocity and linear acceleration in world frame
v0 = R0 * V0;
v0dot = R0 * ( V0dot + vec2skew(O0) * V0 );

% Prediction of linear components using the default Newmark-Beta interpolation
% scheme
v0dot_p = zeros(3, 1);
[r0_p, v0_p] = nwmrkinterp(r0, v0, v0dot, v0dot_p, options);

% Transform world-frame velocities into body-frame velocities
V0_p    = R0t_p * v0_p;
V0dot_p = R0t_p * v0dot_p - vec2skew(O0_p) * V0_p;

% Build twists and twist velocities
eta0_p    = [ O0_p    , V0_p    ];
eta0dot_p = [ O0dot_p , V0dot_p ];

% Elastic coordinates prediction
qeddot_p = 0 .* qeddot;
[qe_p, qedot_p] = nwmrkinterp(qe, qedot, qeddot, qeddot_p, options);

% Bundle rigid coordinates with elastic coordinates
up     = bundle(Q0_p, r0_p, qe_p);
udotp  = bundle(eta0_p,     qedot_p);
uddotp = bundle(eta0dot_p,  qeddot_p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
