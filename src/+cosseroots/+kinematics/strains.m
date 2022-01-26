function [xi, xidot, xiddot] = strains(rod, s, qe, qedot, qeddot)
%% STRAINS 
%
% XI = STRAINS(ROD, S, QE)
%
% [XI, XIDOT] = STRAINS(ROD, S, QE, QEDOT)
%
% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, QE, QEDOT, QEDDOT)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   QE                  Description of argument QE
%
%   QEDOT               Description of argument QEDOT
%
%   QEDDOT              Description of argument QEDDOT
%
% Outputs:
%
%   XI                  Description of argument XI
%
%   XIDOT               Description of argument XIDOT
%
%   XIDDOT              Description of argument XIDDOT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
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
narginchk(max(3, 2 + nargout), 5);

% XI = STRAINS(___)
% [XI, XIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT] = STRAINS(___)
nargoutchk(0, 3);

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

% Evaluate basis function along path coordinates
phi = cosseroots.basis(rod, s);

% Selector matrices of rod
B    = rod.B;
Bbar = rod.BBar;

% Reference strain
xi_a0 = rod.ReferenceStrainAllowed;
% Constrained strains
xi_c  = rod.ReferenceStrainConstrained;

% Strains (vectorized code)
xi = B * ( ...
  permute( ...
      sum(phi .* permute(qe, [2, 1]), 2) ...
    , [1, 3, 2] ...
  ) + ...
  + xi_a0 ...
) + ...
+ Bbar * xi_c;

% Strain rates
xidot = zeros(6, ns);
if ~isempty(qedot)
  xidot = B * permute(sum(phi .* permute(qedot, [2, 1]), 2), [1, 3, 2]);
end

% Strain accelerations
xiddot = zeros(6, ns);
if ~isempty(qeddot)
  xiddot = B * permute(sum(phi .* permute(qeddot, [2, 1]), 2), [1, 3, 2]);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
