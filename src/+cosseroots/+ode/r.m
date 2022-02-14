function [A, b] = r(rod, s, Q, r, xi, eta, xidot, etadot, xiddot)%#codegen
%% R Differential equation of positions with respect to path coordinate
%
% [A, B] = R(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
%
% DRDS = R(___)
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
%
%   Q                       Description of argument Q
%
%   R                       Description of argument R
%
%   XI                      Description of argument XI
%
%   ETA                     Description of argument ETA
%
%   XIDOT                   Description of argument XIDOT
%
%   ETADOT                  Description of argument ETADOT
%
%   XIDDOT                  Description of argument XIDDOT
%
% Outputs:
%
%   DRDS                    Description of argument DRDS
%
%   A                       Description of argument A
%
%   B                       Description of argument B



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-11
% Changelog:
%   2022-02-11
%       * Except quaternion Q to be normalized when calling this function
%       * Ensure quaternions are normalized before using them
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = R(___)`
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

% R(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
narginchk(9, 9);

% R(___)
% DRDS = R(___)
% [A, B] = R(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;

% Split strains into angular and linear strains
[~, G] = cosseroots.kinematics.splitstrain(xi);

% Build matrices for linear ODE
A = zeros(3, 3, numel(s));
b = permute(pagemult(quat2rotm(Q), permute(G, [1, 3, 2])), [1, 3, 2]);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DRDS = R(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(r, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
