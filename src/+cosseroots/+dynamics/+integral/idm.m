function F0Qa = idm(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, F1, options)%#codegen
%% IDM Inverse dynamics model for integral kinematics
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA0                    6x1 vector of proximal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA0DOT                 6x1 vector of proximal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   F0                      6x1 vector of proximal external forces.
%
%   QA                      Ex1 vector of generalized internal stresses.
%
% See also:
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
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

% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
narginchk(10, 10);

% IDM(___)
% F0QA = IDM(___)
nargoutchk(0, 1);



%% Algorithm

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
[~, yf] = cosseroots.kinematics.integral.forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, [], options);
y1      = transpose(yf(end,:));
[Q1, r1, eta1, eta1dot] = unbundle(y1, 4, 3, 6, 6);
g1 = tform(Q1, r1);

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
% Note that s_0(1) == 1 and s_0(end) = 0
% [s_0, y_0] = cosseroots.kinematics.backward(...);
[~, yb] = cosseroots.kinematics.integral.backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options);
y0      = transpose(yb(end,:));

% Evaluate root wrench and generalized internal forces
% Y0 = [ Q0(4x1) , R0(3x1) , ETA0(6x1) , ETA0DOT(6x1) , F0(6x1) , QA(Ex1) ]
[~, F0Qa] = unbundle(y0, 4 + 3 + 6 + 6, -1);
% F0 = -F0;
% Qa = -Qa; % TODO: stable but incorrect
% Qa = +Qa; % TODO: unstable but correct
F0Qa = -F0Qa;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
