function [xi, xidot, xiddot] = strains(rod, s, q, qdot, qddot)
%% STRAINS 
%
% XI = STRAINS(ROD, S, Q)
%
% [XI, XIDOT] = STRAINS(ROD, S, Q, QDOT)
%
% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, Q, QDOT, QDDOT)
% 
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       1xN array of abscissae at which to evaluate strains.
%
%   Q                       ExK array of generalized strain positions.
%
%   QDOT                    ExK array of generalized strain velocities.
%
%   QDDOT                   ExK array of generalized strain accelerations.
%
% Outputs:
%
%   XI                      6xNxK array of strains.
%
%   XIDOT                   6xNxK array of strain velocities.
%
%   XIDDOT                  6xNxK array of strain accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Remove outputs of strain Jacobians (@todo move into tits own function)
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-01
%       * Update H1 documentation
%   2022-02-07
%       * Fix H1 documentation: size of output arguments
%       * Add output arguments for Jacobians of strains, strain rates, and
%       strain accelerations
%   2022-02-05
%       * Vectorize code also in generalized strain coordinates.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-12
%     * Update `NARGINCHK` to match correctly the number of inputs given and
%     outputs requested
%     * Allow for only some of the strains and strain rates to be calculated
%     * Introduce vectorized calculation of strains
%   2021-11-05
%     * Move into package `boyer2021.kinematics`
%   2021-10-21
%     * Add `narginchk` and `nargoutchk`
%   2021-10-07
%     * Initial release



%% Parse arguments

% STRAINS(ROD, S, Q)
% STRAINS(ROD, S, Q, QDOT)
% STRAINS(ROD, S, Q, QDOT, QDDOT)
% We calculate the number of input arguments by the number of output arguments:
%                       STRAINS(ROD, S, Q)              => [3, 5]
%  XI                 = STRAINS(ROD, S, Q)              => [3, 5]
% [XI, XIDOT]         = STRAINS(ROD, S, Q, QDOT)        => [4, 5]
% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, Q, QDOT, QDDOT) => [5, 5]
narginchk(3, 5);

% XI = STRAINS(___)
% [XI, XIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT] = STRAINS(___)
nargoutchk(0, 3);

% Number of elastic coordinates needed to set default values for QEDOT and
% QDDOT
nq = rod.NQ;

% STRAINS(ROD, S, Q)
if nargin < 4 || isempty(qdot)
  qdot = zeros(nq, 0);
end

% STRAINS(ROD, S, Q, QDOT)
if nargin < 5 || isempty(qddot)
  qddot = zeros(nq, 0);
end



%% Calculate strains

% Count length of path coordinate
ns = numel(s);

% Initialize variablres
z6_ns = zeros(6, ns);
xidot   = z6_ns;
xiddot  = z6_ns;

% Evaluate basis function along path coordinates
phi = cosseroots.basis(rod, s);

% Selector matrices of rod
B    = rod.B;
Bbar = rod.BBar;

% Reference strain
xi_a0 = rod.ReferenceStrainAllowed;
% Constrained strains
xi_c  = rod.ReferenceStrainConstrained;

% Strains
xi = pagemult(B, permute(sum(phi .* permute(q, [3, 1, 4, 2]), 2), [1, 3, 4, 2]) + xi_a0) + Bbar * xi_c;

% Strain rates
if ~isempty(qdot)
  xidot = pagemult(B, permute(sum(phi .* permute(qdot, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
  
end

% Strain accelerations
if ~isempty(qddot)
  xiddot = pagemult(B, permute(sum(phi .* permute(qddot, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
