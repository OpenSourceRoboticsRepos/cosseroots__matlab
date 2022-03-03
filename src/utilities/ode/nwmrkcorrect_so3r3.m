function [gn, etan, etadotn] = nwmrkcorrect_so3r3(gp, etap, etadotp, du, options)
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
%   GP                      7x1 array of predicted configuration
%                           parametrization.
% 
%   ETAP                    6x1 array of predicted twists.
% 
%   ETADOTP                 6x1 array of predicted twist velocities.
%
%   DU                      6x1 array of Newmark-Beta correction update.
%
%   OPTIONS                 Structure of Newmark-Beta integrator parameters.
%
% Outputs:
%
%   GN                      7x1 array of corrected configuration
%                           parametrization.
% 
%   ETAN                    6x1 array of corrected twists.
% 
%   ETADOTN                 6x1 array of corrected twist velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-03
% Changelog:
%   2022-03-03
%       * Remove `0` (zero) in variable names as this generic function does not
%       need this distinction
%       * Remove not used `CORRECT_{G0,ETA0,ETA0DOT}` functions from this file
%   2022-03-02
%       * Rename variables to match their SO(3)xR(3) names
%       * Remove prediction of elastic coordinates away and make this function
%       predict only on SO(3) rather than be generic for the rod dynamics
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKCORRECT_SO3R3(GP, ETAP, ETADOTP, DU, OPTIONS)
narginchk(5, 5);

% [GN, ETAN, ETADOTN] = NWMRKCORRECT_SO3R3(___)
nargoutchk(3, 3);



%% Algorithm

% Extract parametrization of Newmark-Beta scheme from options structure
b = odeget(options, 'Beta',     1 / 6,    'fast');
g = odeget(options, 'Gamma',    1 / 2,    'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

% Split data at time step K
[Q_p, r_p] = unbundle(gp, 4, 3);

% Current rotation matrix
R_p = quat2rotm(Q_p);
[O_p,    V_p]    = unbundle(etap, 3, 3);
[Odot_p, Vdot_p] = unbundle(etadotp, 3, 3);

% Split increment of twists into angular and linear increments
[dT, dV] = unbundle(du, 3, 3);

% Obtain the predicted convected relative (incremental) rotation THETA_P from
% the predicted angular velocities and angular accelerations
T_p = nwmrkinterp([ 0.0 ; 0.0 ; 0.0], O_p, Odot_p, zeros(3, 1), options);

% With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
% of the convected relative rotation and the associated angular velocities and
% accelerations.
[T_n, O_n, Odot_n] = nwmrkcorrect(T_p, O_p, Odot_p, dT, options);
% T0_n = T0_p + b * h2 * dT0;

% % Corrected angular velocities and accelerations
% O0_n    = O0_p    + g * h * dT0;
% O0dot_n = O0dot_p +         dT0;

% Corrected rotation matrix and its associated quaternion
R_n  = R_p * expSO3(T_n);
Rt_n = transpose(R_n);
Q_n  = rotm2quat(R_n);

% Predicted velocities and accelerations in world frame
v_p    = R_p * V_p;
vdot_p = R_p * ( Vdot_p + vec2skew(O_p) * V_p );

% Corrected linear positions, velocities, and accelerations in world frame
r_n    = r_p    + b * h2 * dV;
v_n    = v_p    + g * h *  dV;
vdot_n = vdot_p +          dV;

% Corrected linear components in body frame
V_n    = Rt_n * v_n;
Vdot_n = Rt_n * vdot_n - vec2skew(O_n) * V_n;

% Bundle rigid coordinates with elastic coordinates
gn      = [ Q_n     ; r_n ];
etan    = [ O_n    ; V_n ];
etadotn = [ Odot_n ; Vdot_n ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
