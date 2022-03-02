function f = distributed(rod, s, g, eta)%#codegen
%% DISTRIBUTED Calculate distributed forces along the rod
%
% FE = DISTRIBUTED(ROD, S, G, ETA) evaluates the distributed forces on the rod
% at path coordinate S with homogeneous transformation G and twist vector ETA.
%
% This function makes use of the ROD object's property `FBar` to evaluate the
% respective distributed in between at 0 < s < 1 (FBar).
% `FBar` must be callbacks of (ROD, S, G, ETA) e.g.,
%   FBar = @(ROD, S, G, ETA) adinv(g) * ROD.Rho * ROD.A * ROD.Gravity;
%
% Inputs:
%
%   ROD                     Rod object.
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
%                           S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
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

% DISTRIBUTED(ROD, S, G)
% DISTRIBUTED(ROD, S, G, ETA)
narginchk(3, 4);

% F = DISTRIBUTED(___)
nargoutchk(0, 1);

% Number of path coordinates for vectorized support
ns = numel(s);

% DISTRIBUTED(ROD, S, G)
if nargin < 4 || isempty(eta)
  eta = zeros(6, ns);
end



%% Algorithm

% Distributed force
if any(inside(s, 0.0, 1.0))
  f = feval(rod.DistributedForces, rod, s, g, eta);
  
% Path coordinate outside boundary, no distributed forces then
else
  f = zeros(6, ns);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
