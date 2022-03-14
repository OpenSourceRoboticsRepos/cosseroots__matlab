  function varargout = idm(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, F1, options)%#codegen
%% IDM Solve the inverse dynamics model of a rod
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
%
% [F0, QA] = IDM(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
%
%   G0                      7x1 homogeneous transformation paramter of
%                           configuration of proximal cross section.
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
%   F0QA                    (6+E)x1 vector of proximal external forces and
%                           generalized internal stresses.
%
%   F0                      6x1 vector of proximal external forces.
%
%   QA                      Ex1 vector of generalized internal stresses.
%
% See also:
%   COSSEROOTS.DYNAMICS.INTEGRAL.IDM COSSEROOTS.DYNAMICS.SPECTRAL.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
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

% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
narginchk(8, 10);

% IDM(___)
% F0QA = IDM(___)
% [F0, QA] = IDM(___)
nargoutchk(0, 2);

% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 9 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.idm']);
F0Qa = fun( ...
    rod ...
  , t ...
  , g0, qe ...
  , eta0, qedot ...
  , eta0dot, qeddot ...
  , F1 ...
  , options ...
);

% [F0, QA] = IDM(___)
if nargout > 1
  [F0, Qa] = unbundle(F0Qa, 6, -1);
  varargout = {F0, Qa};
  
% IDM(___)
% F0QA = IDM(___)
else
  varargout = {F0Qa};
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
