function [gp, etap, etadotp] = nwmrkpredict_so3r3(g, eta, etadot, options)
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
% Date: 2022-05-03
% Changelog:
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

% Unbundle solutions into its components
R = tform2rotm(g);
r = tform2trans(g);

% Split twists into linear and angular components
[O,    V]    = unbundle(eta, 3, 3);
[Odot, Vdot] = unbundle(etadot, 3, 3);

% Prediction angular components using standard Newmark-Beta prediction, however,
% with a zero-position for the angular position
[T_p, O_p, Odot_p] = nwmrkpredict(zeros(3, 1), O, Odot, options);

% Predict next rotation matrix and the respective Quaternion
R_p  = R * expSO3(T_p);
Rt_p = transpose(R_p);
Q_p  = rotm2quat(R_p);

% Linear velocity and linear acceleration in world frame
v    = R * V;
vdot = R * ( Vdot + vec2skew(O) * V );

% Prediction of linear components using the default Newmark-Beta prediction
% formula
[r_p, v_p, vdot_p] = nwmrkpredict(r, v, vdot, options);

% Transform world-frame velocities into body-frame velocities
V_p    = Rt_p * v_p;
Vdot_p = Rt_p * vdot_p - vec2skew(O_p) * V_p;

% Assign outputs
gp      = [ Q_p    ; r_p ];
etap    = [ O_p    ; V_p    ];
etadotp = [ Odot_p ; Vdot_p ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
