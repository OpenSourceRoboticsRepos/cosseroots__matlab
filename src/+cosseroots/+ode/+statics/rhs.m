function dqds = rhs(rod, t, Q, r, qe, F1)%#codegen
%% RHS
%
% DQDS = RHS(ROD, T, Q, R, QE, F1)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate right-hand side
%
%   Q                       4x1 array of proximal rotation.
%
%   R                       3x1 array of proximal position.
%
%   QE                      Ex1 vector of elastic positions.
%
%   F1                      6x1 vector of distal rod forces.
%
% Outputs:
%
%   DQDS                    Ex1 array of change of state of first-order
%                           quasi-statics ODE.
%
% See also:
%   COSSEROOTS.ODE.STATICS.MASS COSSEROOTS.STATICS.ODE COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Change arguments to `Q, R, QE, F1` to be in line with other ODE
%       functions
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Update H1 documentation
%       * Remove argument `VARARGIN`
%       * Move into package `BOYER2021.ODE.STATICS`
%       * Rename to `RHS`
%   2021-12-17
%       * Add `G0` as function argument
%       * Replace use of `ROD.G0` with argument `G0`
%       * Replace use of `ROD.ETA0DOT` with 0 (zero)
%       * Fix H1 documentation
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-20
%       * Initial release



%% Parse arguments

% RHS(ROD, T, Q, R, QE, F1)
narginchk(6, 6);

% RHS(___)
% DQDS = RHS(___)
nargoutchk(0, 1);



%% Algorithm

% Zero strain velocities and accelerations
zero_qe = 0 .* qe;
% Zero twist velocities and twist accelerations on proximal end
zero_eta0 = [ 0.0 ; 0.0  ; 0.0  ; 0.0  ; 0.0  ; 0.0 ];

% Calculate generalized strain forces Qc
[~, Qc] = cosseroots.dynamics.idm( ...
    rod ...
  , t ...               % T
  , tform(Q, r) ...     % G0
  , qe ...              % QE
  , zero_eta0 ...       % ETA0
  , zero_qe ...         % QEDOT
  , zero_eta0 ...       % ETA0DOT
  , zero_qe ...         % QEDDOT
  , F1 ...              % F1
);

% Calculate ODE's right-hand side of Dee * dqe + Kee * qe = -Qc
dqds = -Qc + ...
        - rod.GeneralizedStiffnessMatrix * qe;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
