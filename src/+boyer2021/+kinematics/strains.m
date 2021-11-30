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
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT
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
% Date: 2021-11-12
% Changelog:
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
narginchk(max(3, 2 + nargout), 5);

% XI = STRAINS(___)
% [XI, XIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT] = STRAINS(___)
nargoutchk(0, 3);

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

% Evaluate basis function along path coordinates
phi = rod.Basis(rod, s);

% Selector matrices of rod
B    = rod.B;
Bbar = rod.Bbar;

% Reference strain
xi_a0 = rod.xi_a0;
% Constrained strains
xi_c  = rod.xi_c;

% Strains (vectorized code)
xi = B * ( ...
  permute( ...
      sum(phi .* permute(q, [2, 1]), 2) ...
    , [1, 3, 2] ...
  ) + ...
  + xi_a0 ...
) + ...
+ Bbar * xi_c;

% Strain rates
xidot = zeros(6, ns);
if ~isempty(qdot)
  xidot = B * permute(sum(phi .* permute(qdot, [2, 1]), 2), [1, 3, 2]);
end

% Strain accelerations
xiddot = zeros(6, ns);
if ~isempty(qddot)
  xiddot = B * permute(sum(phi .* permute(qddot, [2, 1]), 2), [1, 3, 2]);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
