function [FcQc, FvQv, M] = lagrangian(rod, t, g0, qe, eta0, qedot, F1)
%% LAGRANGIAN Calculate components of the Lagrangian moel of a rod
%
% [FCQC, FVQV, M] = LAGRANGIAN(ROD, T, G0, QE, ETA0, QEDOT)
%
% [FCQC, FVQV, M] = LAGRANGIAN(ROD, T, G0, QE, ETA0, QEDOT, F1)
%
% FCQC = LAGRANGIAN(____) only returns the configuration dependent generalized
% forces.
%
% [FCQC, FVQV] = LAGRANGIAN(____) also returns the velocity dependent
% generalized forces.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to calculate Lagrangian.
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
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   FCQC                    (6+E)x1 array of configuration-dependent forces.
%
%   FVQV                    (6+E)x1 array of velocity-dependent forces.
%
%   M                       (6+E)x(6+E) mass matrix.
%
% See also:
%   COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-01
%       * Update H1 documentation
%   2022-02-03
%       * Fix H1 documentation
%   2022-02-02
%       * Rename to `LAGRANGIAN`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%       * Update internal variable names for mass matrix columns to be the same
%       * Use pre-calculated for-loop arguments in mass matrix for-loops
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-10-22
%       * Initial release
% Todo:
%   * Find correct name for this function as it is not the Inverse Newton-Euler
%   algorithm



%% Parse arguments

% LAGRANGIAN(ROD, T, G0, QE, ETA0, QEDOT)
% LAGRANGIAN(ROD, T, G0, QE, ETA0, QEDOT, F1)
narginchk(6, 7);

% LAGRANGIAN(___)
% FCQC = LAGRANGIAN(___)
% [FCQC, FVQV] = LAGRANGIAN(___)
% [FCQC, FVQV, M] = LAGRANGIAN(___)
nargoutchk(0, 3);

% LAGRANGIAN(ROD, T, G0, QE, ETA0, QEDOT)
if nargin < 7 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end



%% Algorithm

% Number of generalized coordinates
n = rod.NQe;

% Vectors of zeros of size of generalized coordinates and reference frame twists
zero_qe   = 0 .* qe;
zero_eta  = 0 .* eta0;

% FCQC = LAGRANGIAN(____)
% [FCQC, FVQV] = LAGRANGIAN(____)
% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Constant terms
FcQc = cosseroots.dynamics.idm( ...
    rod ...
  , t ...             # T
  , g0 ...            # G0
  , qe ...            # QE
  , zero_eta ...      # ETA0
  , zero_qe ...       # QEDOT
  , zero_eta ...      # ETA0DOT
  , zero_qe ...       # QEDDOT
  , F1 ...            # F1
);

% [FCQC, FVQV] = LAGRANGIAN(____)
% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Velocity-dependent terms
if nargout > 1
  FvQv = cosseroots.dynamics.idm( ...
      rod ...
    , t ...             % T
    , g0 ...            # G0
    , qe ...            # QE
    , eta0 ...          # ETA0
    , qedot ...         # QEDOT
    , zero_eta ...      # ETA0DOT
    , zero_qe ...       # QEDDOT
    , F1 ...            # F1
  ) - FcQc;
  
end

% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Columns of mass matrix of reference frame
if nargout > 2
  M0Me0 = zeros(6 + n, 6);
  Di = eye(6, 6);
  
  for di = [1,2,3,4,5,6]
    M0Me0(:,di) = cosseroots.dynamics.idm( ...
        rod ...
      , t ...             # T
      , g0 ...            # G0
      , qe ...            # QE
      , zero_eta ...      # ETA0
      , zero_qe ...       # QEDOT
      , Di(:,di) ...      # ETA0DOT
      , zero_qe ...       # QEDDOT
      , F1 ...            # F1
    ) - FcQc;

  end

  % Columns of mass matrix of generalized strain coordinates
  M0eMee = zeros(6 + n, n);
  Da = eye(n, n);
  dax = 1:n;
  for da = dax
    M0eMee(:,da) = cosseroots.dynamics.idm( ...
        rod ...
      , t ...             # T
      , g0 ...            # G0
      , qe ...            # QE
      , zero_eta ...      # ETA0
      , zero_qe ...       # QEDOT
      , zero_eta ...      # ETA0DOT
      , Da(:,da) ...      # QEDDOT
      , F1 ...            # F1
    ) - FcQc;

  end

  % Stack sub-mass matrices along rows
  M = [ M0Me0 , M0eMee ];

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
