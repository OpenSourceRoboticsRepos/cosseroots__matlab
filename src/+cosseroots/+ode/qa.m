function [A, b] = qa(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, lambda, qa)%#codegen
%% QA Differential equation of generalized strains with respect to path coordinate
%
% [A, B] = QA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, QA)
%
% DQADS = QA(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate QA ODE.
% 
%   S                       Nx1 array of path coordinates.
%
%   Q                       4xN array of quaternions.
%
%   R                       3xN array of positions.
%
%   XI                      6xN array of strain positions.
%
%   ETA                     6xN array of cross-section twist.
%
%   XIDOT                   6xN array of strain velocities.
%
%   ETADOT                  6xN array of cross-section twist velocities.
%
%   XIDDOT                  6xN array of strain accelerations.
%
%   LAMBDA                  6xN vector of cross-section internal stresses.
%
%   QA                      ExN vector of generalized internal stresses.
%
% Outputs:
%
%   DQADS                   ExN array of changes of generalized internal
%                           stresses over path coordinate.
%
%   A                       ExExN array of linear form of the ODE.
%
%   B                       ExN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = QA(___)`
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%       * Rename argument `LS` to `LAMBDAS`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-13
%       * Initial release



%% Parse arguments

% QA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, QA)
narginchk(12, 12);

% QA(___)
% DQADS = QA(___)
% [A, B] = QA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;

% Build matrices for linear ODE
A = zeros(nqe, nqe, numel(s));
b = permute( ...
    pagemult( ...
        -permute( ...
            pagemult( ...
                rod.B ...
              , cosseroots.basis(rod, s) ...
            ) ...
          , [2, 1, 3] ...
        ) ...
      , permute(lambda, [1, 3, 2]) ...
    ) ...
  , [1, 3, 2] ...
);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DQADS = QA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(qa, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
