function f = distributed(rod, t, s, g, eta)%#codegen
%% DISTRIBUTED Calculate distributed forces along the rod
%
% FE = DISTRIBUTED(ROD, T, S, G, ETA) evaluates the distributed forces on the
% rod at path coordinate S with homogeneous transformation G and twist vector
% ETA.
%
% This function makes use of the ROD object's property `FBar` to evaluate the
% respective distributed in between at 0 < s < 1 (FBar).
% `FBar` must be callbacks of (ROD, S, G, ETA) e.g.,
%   FBar = @(ROD, S, G, ETA) ROD.Rho * ROD.A * ROD.Gravity;
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate distributed forces.
% 
%   S                       Path coordinate at which the distributed forces are
%                           being evaluated.
% 
%   G                       4x4 homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6x1 vector of cross-section twists at S.
%
% Outputs:
%
%   FE                      6x1 vector of distributed forces at path coordinate
%                           S expressed in body coordinates.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Rewrite function to a quicker implementation by element-wise zeroing
%       distributed forces outside their valid range
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Fix calculation of distributed forces such that they are as long as S
%       yet non-zero only where S \in (0, 1) i.e., the open interval
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Remove output argument for Jacobian of distributed forces again.
%   2022-02-09
%       * Add output argument for Jacobian of distributed forces
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Use function `INSIDE` for better code readability
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%       * Rename `BOYER2021.FORCES.EXTERNAL` to `BOYER2021.FORCES.DISTRIBUTED`
%   2021-12-15
%       * Initial release



%% Parse arguments

% DISTRIBUTED(ROD, T, S, G)
% DISTRIBUTED(ROD, T, S, G, ETA)
narginchk(4, 5);

% F = DISTRIBUTED(___)
nargoutchk(0, 1);

% Number of path coordinates for vectorized support
ns = numel(s);

% DISTRIBUTED(ROD, T, S, G)
if nargin < 5 || isempty(eta)
  eta = zeros(6, ns);
end



%% Algorithm

% Distributed forces are zero on s = { 0 , 1 }, otherwise the distributed forces
% as defined on the rod
f = feval(rod.DistributedForces, rod, t, s, g, eta) .* ( 0.0 < s & s < 1.0 );


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
