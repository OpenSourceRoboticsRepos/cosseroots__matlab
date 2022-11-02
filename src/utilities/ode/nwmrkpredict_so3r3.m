function [Tp, etap, etadotp] = nwmrkpredict_so3r3(T, eta, etadot, options)
%% NWMRKPREDICT_SO3R3 Newmark-Beta prediction step in SO3 x R3
%
% [GP, ETAP, ETADOTP] = NWMRKPREDICT_SO3R3(G, ETA, ETADOT) predicts next
% homogeneous transformations GP, twists ETAP, and twist velocities ETADOTP
% based on current homogeneous transoformation G, twists ETA, and twist
% velocities ETADOT.
%
% NWMRKPREDICT_SO3R3(___, OPTIONS) uses non-default options structure OPTIONS
% for parametrization of Newmark-Beta scheme.
%
% Inputs:
%
%   G                       7x1 array of current configuration parametrization.
% 
%   ETA                     6x1 array of current twists.
% 
%   ETADOT                  6x1 array of current twist velocities.
% 
%   OPTIONS                 Structure of parameters for Newmark-Beta
%                           intergrator.
%
% Outputs:
%
%   GP                      7x1 array of predicted configuration
%                           parametrization.
% 
%   ETAP                    6x1 array of predicted twists.
% 
%   ETADOTP                 6x1 array of predicted twist velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-02
% Changelog:
%   2022-08-02
%       * Unify code to match almost that of `NWMRKCORRECT_SO3R3`
%   2022-05-03
%       * Use `TFORM2ROTM` and `TFORM2TRANS` instead of `UNBUNDLE` when handling
%       homogeneous transformation `G`
%   2022-03-03
%       * Use Newmark-Beta prediction for calculation of angular values rather
%       than Newmark-Inteprolation
%   2022-03-02
%       * Rename variables to match their SO(3)xR(3) names
%       * Remove prediction of elastic coordinates away and make this function
%       predict only on SO(3) rather than be generic for the rod dynamics
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Fix bugs in implementation
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKPREDICT_SO3R3(G, ETA, ETADOT, OPTIONS)
narginchk(4, 4);

% [GP, ETAP, ETADOTP] = NWMRKPREDICT_SO3R3(___)
nargoutchk(3, 3);



%% Algorithm

% Split data at time step K
Q_p = tform2quat(T);
r_p = tform2trvec(T);
% Current rotation matrix
R_p = quat2rotm(Q_p);

% Split twists into linear and angular components
O_p = twist2ang(eta);
% V_p = twist2lin(eta_p);
Odot_p = twist2ang(etadot);
% Vdot_p = twist2lin(etadot_p);

% With this formula and DOI:10.1002/nme.1620310103 we can do a simple correction
% of the convected relative rotation and the associated angular velocities and
% accelerations.
T_p = [ 0.0 ; 0.0 ; 0.0 ];
[T_n, O_n, Odot_n] = nwmrkpredict(T_p, O_p, Odot_p, options);

% Corrected rotation matrix and its associated quaternion
R_n  = R_p * expSO3(T_n);
Q_n  = rotm2quat(R_n);

% Convert body-frame velocities, accelerations into world-frame quantities
[~, v_p, a_p] = SE32SO3xR3(T, eta, etadot);

% Corrected linear positions, velocities, and accelerations in world frame
[r_n, v_n, a_n] = nwmrkpredict( ...
    r_p ...
  , twist2lin(v_p) ...
  , twist2lin(a_p) ...
  , options ...
);

% Project coordinates from SO(3) x IR(3) into SE(3)
[Tp, etap, etadotp] = SO3xR32SE3( ...
    tform(quat2rotm(Q_n), r_n) ...
  , cart2twist(O_n, v_n) ...
  , cart2twist(Odot_n, a_n) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
