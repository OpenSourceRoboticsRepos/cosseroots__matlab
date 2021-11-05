function [xi, xidot, xiddot] = strains(rod, s, q, qdot, qddot)
%% STRAINS 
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
% Date: 2021-11-05
% Changelog:
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-21
%       * Add `narginchk` and `nargoutchk`
%   2021-10-07
%       * Initial release



%% Parse arguments

% [XI, XIDOT, XIDDOT] = STRAINS(ROD, S, Q, QDOT, QDDOT)
narginchk(5, 5);

% XI = STRAINS(___)
% [XI, XIDOT] = STRAINS(___)
% [XI, XIDOT, XIDDOT] = STRAINS(___)
nargoutchk(1, 3);



%% Calculate strains

ns = numel(s);
xi     = zeros(6, ns);
xidot  = zeros(6, ns);
xiddot = zeros(6, ns);

B    = rod.B;
Bbar = rod.Bbar;

% Reference strain
xi_a0 = rod.xi_a0;
% Constrained strains
xi_c  = rod.xi_c;

% Loop over all values of `s`
for is = 1:ns
  % Evaluate basis
  phi = rod.Basis(rod, s(is));
  
  % Strain
  xi(:,is)     = B * (phi * q + xi_a0) + Bbar * xi_c;
  % Strain rate
  xidot(:,is)  = B * phi * qdot;
  % Strain acceleration
  xiddot(:,is) = B * phi * qddot;
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
