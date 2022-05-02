function [FcQc, FvQv, M] = lagrangian(rod, t, xk, xe, F1)%#codegen
%% LAGRANGIAN Calculate components of the Lagrangian moel of a rod
%
% [FCQC, FVQV, M] = LAGRANGIAN(ROD, T, XK, XE, F1)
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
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



%% Parse arguments

% LAGRANGIAN(ROD, T, XK, XE, F1)
narginchk(5, 5);

% LAGRANGIAN(___)
% FCQC = LAGRANGIAN(___)
% [FCQC, FVQV] = LAGRANGIAN(___)
% [FCQC, FVQV, M] = LAGRANGIAN(___)
nargoutchk(0, 3);



%% Algorithm

% Number of generalized coordinates
nqe = rod.NQe;

% FCQC = LAGRANGIAN(____)
% [FCQC, FVQV] = LAGRANGIAN(____)
% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Constant terms
FcQc = cosseroots.dynamics.idm( ...
    rod ...
  , t ...             # T
  , cosseroots.state.kinematics(xk.g) ...
  , cosseroots.state.joint(xe.q) ...
  , F1 ...            # F1
);

% [FCQC, FVQV] = LAGRANGIAN(____)
% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Velocity-dependent terms
if nargout > 1
  FvQv = cosseroots.dynamics.idm( ...
      rod ...
    , t ...             % T
    , cosseroots.state.kinematics(xk.g, xk.eta) ...
    , cosseroots.state.joint(xe.q, xe.qdot) ...
    , F1 ...            # F1
  ) - FcQc;
  
end

% [FCQC, FVQV, M] = LAGRANGIAN(____)
% Columns of mass matrix of reference frame
if nargout > 2
  M = zeros(6 + nqe, 6 + nqe);
  Dqr = eye(6, 6);
  for iqr = [1,2,3,4,5,6]
    M(:,iqr) = cosseroots.dynamics.idm( ...
        rod ...
      , t ...             # T
      , cosseroots.state.kinematics(xk.g, [], Dqr(:,iqr)) ...
      , cosseroots.state.joint(xe.q) ...
      , F1 ...            # F1
    ) - FcQc;

  end

  % Columns of mass matrix of generalized strain coordinates
  Dqe = eye(nqe, nqe);
  dax = 1:nqe;
  for iqe = dax
    M(:,6 + iqe) = cosseroots.dynamics.idm( ...
        rod ...
      , t ...             # T
      , cosseroots.state.kinematics(xk.g) ...
      , cosseroots.state.joint(xe.q, [], Dqe(:,iqe)) ...
      , F1 ...            # F1
    ) - FcQc;
  
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
