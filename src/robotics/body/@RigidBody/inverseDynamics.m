function tau = inverseDynamics(obj, g, eta, etadot, fext)%#codegen
%% INVERSEDYNAMICS Calculate inverse dynamics of a rigid body
%
% TAU = INVERSEDYNAMICS(OBJ, G) calculates the actuation forces TAU needed to
% generate the rigid body's generalized positions G.
%
% TAU = INVERSEDYNAMICS(OBJ, G, ETA) includes generalized twists ETA in the
% calculation.
%
% TAU = INVERSEDYNAMICS(OBJ, G, ETA, ETADOT) includes generalized body twist
% velocities ETADOT in the calculation.
%
% TAU = INVERSEDYNAMICS(OBJ, G, ETA, ETADOT, FEXT) considers external force FEXT
% in base coordinates in the calculation.
%
% Inputs:
%
%   OBJ                     Rigid body object.
% 
%   G                       7xN array of body positions.
% 
%   ETA                     6xN array of body twists.
% 
%   ETADOT                  6xN array of body twist velocities.
% 
%   FEXT                    6xN array of external forces in base coordinates.
%
% Outputs:
%
%   TAU                     6xN array of generalized actuation forces to attain
%                           G, ETA, ETADOT under FEXT.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% INVERSEDYNAMICS(OBJ, G)
% INVERSEDYNAMICS(OBJ, G, ETA)
% INVERSEDYNAMICS(OBJ, G, ETA, ETADOT)
% INVERSEDYNAMICS(OBJ, G, ETA, ETADOT, FEXT)
narginchk(2, 5);

% INVERSEDYNAMICS(___)
% TAU = INVERSEDYNAMICS(___)
nargoutchk(0, 1);

% Number of samples
ns = size(g, 2);

% INVERSEDYNAMICS(OBJ, G)
if nargin < 3 || isempty(eta)
  eta = twistzeros(ns);
end

% INVERSEDYNAMICS(OBJ, G, ETA)
if nargin < 4 || isempty(etadot)
  etadot = twistzeros(ns);
end

% INVERSEDYNAMICS(OBJ, G, ETA, ETADOT)
if nargin < 5 || isempty(fext)
  fext = zeros(6, ns);
end



%% Algorithm

% Local variables
M = obj.SpatialInertiaMatrix;

% Project external forces from base coordinates to body coordinates
Fext = permute(pagemult(permute(Ad(g), [2, 1, 3]), permute(fext, [1, 3, 2])), [1, 3, 2]);

% Needed actuation
tau = M * etadot + ...
      - permute(pagemult(permute(ad(eta), [2, 1, 3]), permute(M * eta, [1, 3, 2])), [1, 3, 2]) + ...
      - Fext;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
