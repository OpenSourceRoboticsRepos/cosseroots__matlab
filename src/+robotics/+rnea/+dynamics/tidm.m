function [F, vF] = tidm(body, t, k, vk)
%% TIDM Tangent of inverse dynamics model of a rigid body
%
% [F, VF] = IDM(BODY, T, K, VK)
%
% Inputs:
%
%   BODY                    Rigid body object.
%
%   T                       Scalar time.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   VK                      Kinematic variation state structure with fields
%                             zeta    6x6
%                             eta     6x6
%                             etadot  6x6
% 
% Outputs:
%
%   F                       6x1 vector of forces needed to achieve this motion.
%
%   VF                      6x6 matrix of variation of F.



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

% TIDM(BODY, T, K, VK)
narginchk(4, 4);

% TIDM(___)
% F = TIDM(___)
% [F, VF] = TIDM(___)
nargoutchk(0, 2);



%% Algorithm

% Quick access to some often used variables
eta     = state2vel(k);
veta    = state2vel(vk);
etadot  = state2acc(k);
vetadot = state2acc(vk);
M       = body.SpatialInertiaMatrix;

% External forces on body
Fext  = value(body.ExternalForce, t, k);
vFext = variation(body.ExternalForce, t, k, vk);

% Total force acting on the system
F = M * etadot + ...
  - permute(ady(eta), [2, 1, 3]) * M * eta + ...
  - Fext;

% Variation of total forces
vF = pagemult(M, vetadot) + ...
    - pagemult(permute(ady(eta), [2, 1, 3]), pagemult(M, veta)) + ...
    - pagemult(-permute(adaty(M * eta), [2, 1, 3]), veta) + ... % - transpose(ady(veta)) * M * eta
    - vFext;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
