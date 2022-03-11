function [xi, xidot, xiddot, jxi, jxidot, jxiddot] = strains(rod, s, qe, qedot, qeddot)
%% STRAINS 
%
% XI = STRAINS(ROD, S, QE)
%
% [XI, XIDOT] = STRAINS(ROD, S, QE, QEDOT)
%
% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, QE, QEDOT, QEDDOT)
% 
% [XI, XIDOT, XIDDOT, JXI] = STRAINS(___)
% 
% [XI, XIDOT, XIDDOT, JXI, JXIDOT] = STRAINS(___)
% 
% [XI, XIDOT, XIDDOT, JXI, JXIDOT, JXIDDOT] = STRAINS(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       1xN array of abscissae at which to evaluate strains.
%
%   QE                      ExK array of generalized strain positions.
%
%   QEDOT                   ExK array of generalized strain velocities.
%
%   QEDDOT                  ExK array of generalized strain accelerations.
%
% Outputs:
%
%   XI                      6xNxK array of strains.
%
%   XIDOT                   6xNxK array of strain velocities.
%
%   XIDDOT                  6xNxK array of strain accelerations.
%
%   JXI                     6xExNxK array of Jacobian of strains.
%
%   JXIDOT                  6xExNxK array of Jacobian of strains velocities.
%
%   JXIDDOT                 6xExNxK array of Jacobian of strains accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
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

% STRAINS(ROD, S, QE)
% STRAINS(ROD, S, QE, QEDOT)
% STRAINS(ROD, S, QE, QEDOT, QEDDOT)
% We calculate the number of input arguments by the number of output arguments:
%                       STRAINS(ROD, S, QE)                => [3, 5]
%  XI                 = STRAINS(ROD, S, QE)                => [3, 5]
% [XI, XIDOT]         = STRAINS(ROD, S, QE, QEDOT)         => [4, 5]
% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, QE, QEDOT, QEDDOT) => [5, 5]
narginchk(3, 5);

% XI = STRAINS(___)
% [XI, XIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI, JXIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI, JXIDOT, JXIDDOT] = STRAINS(___)
nargoutchk(0, 6);

% Number of elastic coordinates needed to set default values for QEDOT and
% QEDDOT
nqe = rod.NQe;

% STRAINS(ROD, S, QE)
if nargin < 4 || isempty(qedot)
  qedot = zeros(nqe, 0);
end

% STRAINS(ROD, S, QE, QEDOT)
if nargin < 5 || isempty(qeddot)
  qeddot = zeros(nqe, 0);
end



%% Calculate strains

% Count length of path coordinate
ns = numel(s);
% Number of different states
nq = size(qe, 2);

% Initialize variablres
z6_ns = zeros(6, ns);
z6_nqe_ns = zeros(6, nqe, ns);
xidot   = z6_ns;
xiddot  = z6_ns;
jxi     = z6_nqe_ns;
jxidot  = z6_nqe_ns;
jxiddot = z6_nqe_ns;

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
xi = pagemult(B, permute(sum(phi .* permute(qe, [3, 1, 4, 2]), 2), [1, 3, 4, 2]) + xi_a0) + Bbar * xi_c;

% Strain rates
if ~isempty(qedot)
  xidot = pagemult(B, permute(sum(phi .* permute(qedot, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
end

% Strain accelerations
if ~isempty(qeddot)
  xiddot = pagemult(B, permute(sum(phi .* permute(qeddot, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
end

% [XI, XIDOT, XIDDOT, JXI] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI, JXIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI, JXIDOT, JXIDDOT] = STRAINS(___)
if nargout > 3
  jxi = repmat(pagemult(B, phi), 1, 1, nq, ns);
end

% [XI, XIDOT, XIDDOT, JXI, JXIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT, JXI, JXIDOT, JXIDDOT] = STRAINS(___)
if nargout > 4
  jxidot = jxi;
end

% [XI, XIDOT, XIDDOT, JXI, JXIDOT, JXIDDOT] = STRAINS(___)
if nargout > 5
  jxiddot = jxi;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
