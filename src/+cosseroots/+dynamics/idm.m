function F0Qa = idm(rod, t, xk, xe, f1, options)%#codegen
%% IDM Solve the inverse dynamics model of a rod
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
%   OPTIONS                 Options structure for the underlying kinematics
%                           solver algorithm. In case of an `ODE` solver, the
%                           options structure must be valid ODE solver options.
%                           In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
%
% Outputs:
%
%   F0QA                    (6+E)x1 vector of [ F0 ; Qa ] with
%                             F0  6x1 vector of proximal external forces
%                             QA  Ex1 vector of generalized internal stresses
%
% See also:
%   COSSEROOTS.DYNAMICS.INTEGRAL.IDM COSSEROOTS.DYNAMICS.SPECTRAL.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-25
% Changelog:
%   2022-07-25
%       * Change argument `F1` to be expected given in world frame
%   2022-05-02
%       * Remove option to return two output arguments F0 and QA
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-04
%       * Fix call of function handle to kinematics solver not being done
%   2022-03-02
%       * Replace `FEVAL` by calling directly the function handle
%   2022-02-03
%       * Add argument `OPTIONS`
%       * Update H1 documentation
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
nargoutchk(0, 2);

% IDM(ROD, T, XK, XE, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.idm']);
F0Qa = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , f1 ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
