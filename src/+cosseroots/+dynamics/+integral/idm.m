function F0Qa = idm(rod, t, xk, xe, f1, options)%#codegen
%% IDM Inverse dynamics model for integral kinematics
%
% F0QA = IDM(ROD, T, XK, XE, F1)
%
% F0QA = IDM(ROD, T, XK, XE, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   F1                      6x1 vector of distal force in world frame.
%
%   OPTIONS                 Options structure compatible with ODESET
%
% Outputs:
%
%   F0QA                    (6+E)x1 vector of [ F0 ; Qa ] with
%                             F0  6x1 vector of proximal external forces
%                             QA  Ex1 vector of generalized internal stresses
%
% See also:
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Fix sign of return value
%   2022-07-26
%       * Update to changed behavior of `FORWARD` and `BACKWARD` kinematics
%       integrators
%   2022-07-25
%       * Change argument `F1` to be expected given in world frame
%   2022-07-21
%       * Respect change of order of state in backwards ODE such that it is
%       [ LAMBDA , QA , Q , R , ETA, ETADOT ]
%   2022-05-02
%       * Remove option to return two output arguments F0 and QA
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Fix H1 documentation
%   2022-02-09
%       * Ensure that Q1 after forward integration is normalized before
%       calculating G1 from it
%   2022-02-07
%       * Fix incorrect `NARGINCHK`
%   2022-02-03
%       * Add argument `OPTIONS`
%       * Mark all arguments required as this is the lowest-level function of
%       the IDM. The caller must know what they're doing.
%       * Remove two output arguments and replace by a single one `F0QA`
%   2022-02-01
%       * Use variable length argument `-1` of `unbundle`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2021-12-14
%       * Move into package `BOYER2021.DYNAMICS`
%       * Add section "See also" in H1
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-10-07
%       * Initial release



%% Parse arguments

% IDM(ROD, T, XK, XE, F1)
% IDM(ROD, T, XK, XE, F1, OPTIONS)
narginchk(5, 6);

% IDM(___)
% F0QA = IDM(___)
nargoutchk(0, 1);

% IDM(ROD, T, XK, XE, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
y1    = cosseroots.kinematics.integral.forward(rod, t, xk, xe, options);
xk_01 = cosseroots.state.kinematics(y1);

% Transform force at distal end from world frame into body frame
F1 = transpose(adg(quat2tform(tform2quat(xk_01.g(:,end))))) * f1;

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
% Note that s_0(1) == 1 and s_0(end) = 0
y0 = cosseroots.kinematics.integral.backward(rod, t, xk_01, xe, F1, options);

% Evaluate root wrench and generalized internal forces
% Y0 = [ F0(6x1) , QA(Ex1) ]
F0Qa = y0;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
