function [Tn, etan, etadotn] = nwmrkcorrect_so3r3(Tp, etap, etadotp, inck, options)
%% NWMRKCORRECT_SO3R3 Newmark-Beta correction step in SO3 x R3
%
% [UN, UDOTN, UDDOTN] = NWMRKCORRECT_SO3R3(UP, UDOTP, UDDOTP, INCK, OPTIONS)
% calculates corrected solutions UN, UDOTN, UDDOTN for a Newmark-Beta step given
% change of solutions INCK. This algorithm respects the properties of SO3 by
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
%   INCK                    6x1 array of Newmark-Beta correction updates.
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
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Fix incorrect call to NWMRKPREDICT instead of NWMRKCORRECT
%   2022-08-02
%       * Unify code to match almost that of `NWMRKPREDICT_SO3R3`
%   2022-04-25
%       * Replace explicit code by functions `TWIST2{ANG,CART,LIN}` and their
%       inversion counterparts
%       * Fix calculation of corrected linear quantities
%   2022-04-22
%       * Use function `SO3XR32SE3` and `SE32SO3xR3` for converting data from
%       respective source space into target space
%       * Perform Newmark update of linear quantities using `NWMRKCORRECT`
%       instead of an explicit equation
%       * Use `TFORM` to create `GN` instead of simple vector concatenation
%   2022-04-07
%       * Rename argument `INCN` to `INCK` indicating the increment at the
%       `K`-th step
%       * Rename argument `DU` to `INCN`
%   2022-03-04
%       * Remove superfluous code that is no longer needed and was already
%       commented out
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

% NWMRKCORRECT_SO3R3(GP, ETAP, ETADOTP, INCK, OPTIONS)
narginchk(5, 5);

% [GN, ETAN, ETADOTN] = NWMRKCORRECT_SO3R3(___)
nargoutchk(3, 3);



%% Algorithm

% Split data at time step K
Q_p = tform2quat(Tp);
r_p = tform2trvec(Tp);
% Current rotation matrix
R_p = quat2rotm(Q_p);

% Split twists into linear and angular components
O_p = twist2ang(etap);
% V_p = twist2lin(eta_p);
Odot_p = twist2ang(etadotp);
% Vdot_p = twist2lin(etadot_p);

% Split increment of twists into angular and linear increments
[inct, incp] = unbundle(inck, 3, 3);

% With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
% of the convected relative rotation and the associated angular velocities and
% accelerations.
T_p = [ 0.0 ; 0.0 ; 0.0 ];
[T_n, O_n, Odot_n] = nwmrkcorrect(T_p, O_p, Odot_p, inct, options);

% Corrected rotation matrix and its associated quaternion
R_n  = R_p * expSO3(T_n);
Q_n  = rotm2quat(R_n);

% Convert body-frame velocities, accelerations into world-frame quantities
[~, v_p, a_p] = SE32SO3xR3(Tp, etap, etadotp);

% Corrected linear positions, velocities, and accelerations in world frame
[r_n, v_n, a_n] = nwmrkcorrect( ...
    r_p ...
  , twist2lin(v_p) ...
  , twist2lin(a_p) ...
  , incp ...
  , options ...
);

% Project coordinates from SO(3) x IR(3) into SE(3)
[Tn, etan, etadotn] = SO3xR32SE3( ...
    tform(quat2rotm(Q_n), r_n) ...
  , cart2twist(O_n, v_n) ...
  , cart2twist(Odot_n, a_n) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
