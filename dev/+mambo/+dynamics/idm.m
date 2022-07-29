function F = idm(body, g, eta, etadot, Fe)
%% IDM Inverse dynamics model of a rigid body
%
% F = IDM(DRONE, G, ETA, ETADOT, FE)
%
% Inputs:
%
%   BODY                    Rigid body object.
% 
%   G                       7x1 homogeneous transformation.
% 
%   ETA                     6x1 vector of twists in body-frame.
% 
%   ETADOT                  6x1 vector of twists velocities in body-frame.
% 
%   FE                      6x1 vector of external forces on drone in spatial
%                           coordinates (excluding gravity).
%
% Outputs:
%
%   F                       6x1 vector of forces needed to achieve this motion.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-18
% Changelog:
%   2022-03-18
%       * Initial release



%% Parse arguments

% IDM(DRONE, G, ETA, ETADOT, FE)
narginchk(5, 5);

% IDM(___)
% F = IDM(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
M = body.MassMatrix;

% IDM formulation for a rigid-body
F = M * etadot + ...
    - transpose(ady(eta)) * M * eta + ...
    - adginv(quat2tform(tform2quat(g))) * Fe;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
