function [A, b] = q(s, k, d, p)%#codegen
%% Q Differential equation of Quaternions with respect to path coordinate
%
% DQDS = Q(S, K, D, P)
%
% [A, B] = Q(___)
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
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   P                       Parameter structure with fields
%                             rod     1x1
%                             time    1x1
%
% Outputs:
%
%   DQDS                    4xN array of changes of quaternion over path
%                           coordinate.
%
%   A                       4x4xN array of linear form of the ODE.
%
%   B                       4xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Simplify variable names of arguments passed
%   2022-08-29
%       * Use `CAT` instead of explicit array creation `[A;B]` for creating the
%       spatial rotation quaternion from strains
%       * Update H1 documentation with missing dimensions of structure fields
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
%   2022-02-07
%       * Change internal variables for less confusing names
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = Q(___)`
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2022-01-18
%       * Initial release



%% Parse arguments

% Q(S, K, D, P)
narginchk(4, 4);

% Q(___)
% DQDS = Q(___)
% [A, B] = Q(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = p.rod.Length;

% Extract variables from states
g      = state2pos(k);
% eta    = state2vel(k);
% etadot = state2acc(k);
xi     = state2pos(d);
% xidot  = state2vel(d);
% xiddot = state2acc(d);

% Split strains into angular and linear strains
[K, ~] = cosseroots.kinematics.splitstrain(xi);

% Build matrices of quaternion ODE
[~, A_k] = quatmat(cat(1, zeros(1, size(K, 2)), K));

% Build matrices for linear ODE
A = 1.0 / 2.0 * A_k;
b = zeros(4, numel(s));

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DQDS = Q(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(tform2quat(g), [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
