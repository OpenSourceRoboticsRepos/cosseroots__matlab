function [A, b] = qa(s, k, d, e, p)%#codegen
%% QA Differential equation of generalized strains with respect to path coordinate
%
% DQADS = QA(S, K, D, E, P)
%
% [A, B] = QA(___)
%
% Inputs:
%
%   S                       1xN array of path coordinates.
%
%   K                       Kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   D                       Deformation state structure with fields
%                             xi      QxN
%                             xidot   QxN
%                             xiddot  QxN
%
%   E                       Effort structure with fields
%                             f       6xN
%                             qa      QxN
%
%   P                       Parameter structure with fields
%                             rod     1x1
%                             time    1x1
%
% Outputs:
%
%   DQADS                   QxN array of changes of generalized internal
%                           stresses over path coordinate.
%
%   A                       QsxN array of linear form of the ODE.
%
%   B                       QxN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Simplify variable names of arguments passed
%   2022-08-29
%       * Update H1 documentation with missing dimensions of structure fields
%   2022-07-26
%       * Unify order of arguments of all `KINEMATICS` and `VARIATION` functions
%       to receive kinematics, deformation, and possibly effort states
%       (respectively their variations thereof) as arguments
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-26
%       * Simplify list of arguments and introduce state structure `X` and
%       parameter structure `P`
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

% QA(S, K, D, E, P)
narginchk(5, 5);

% QA(___)
% DQADS = QA(___)
% [A, B] = QA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
rod = p.rod;
L   = rod.Length;
nq  = rod.NQ;

% Extract variables from states
% g      = state2pos(k);
% eta    = state2vel(k);
% etadot = state2acc(k);
% xi     = state2pos(d);
% xidot  = state2vel(d);
% xiddot = state2acc(d);
f      = state2inertial(e);
qa     = state2actuation(e);

% Build matrices for linear ODE
A = zeros(nq, nq, numel(s));
b = permute( ...
    pagemult( ...
        -permute( ...
            pagemult( ...
                rod.B ...
              , cosseroots.basis(rod, s) ...
            ) ...
          , [2, 1, 3] ...
        ) ...
      , permute(f, [1, 3, 2]) ...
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
