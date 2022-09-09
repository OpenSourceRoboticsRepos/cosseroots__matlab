function F = idm(bdy, t, k)
%% IDM Inverse dynamics model of a rigid body
%
% F = IDM(BDY, T, K)
%
% Inputs:
%
%   BDY                     Rigid body object.
%
%   T                       Scalar time.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
% 
% Outputs:
%
%   F                       6x1 vector of forces needed to achieve this motion.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-23
% Changelog:
%   2022-08-23
%       * Move function into `RNEA.DYNAMICS` package
%   2022-08-04
%       * Add argument `T`
%       * Use `ROBOTICS.FORCE.EXTERNAL` to calculate external force
%   2022-08-01
%       * Initial release



%% Parse arguments

% IDM(BDY, T, K)
narginchk(3, 3);

% IDM(___)
% F = IDM(___)
nargoutchk(0, 1);



%% Algorithm

% Quick access to some often used variables
eta    = k2eta(k);
etadot = k2etadot(k);
M      = bdy.SpatialInertiaMatrix;

% External forces on body
Fext = value(bdy.ExternalForce, bdy, t, k);

% Total force acting on the system
F = M * etadot + ...
  - permute(ady(eta), [2, 1, 3]) * M * eta + ...
  - Fext;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
