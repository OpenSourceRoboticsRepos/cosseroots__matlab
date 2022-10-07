function dvkds = odeTangentReconstruction(obj, s, k, d, vk, vd, p)%#codegen
%% ODETANGENTRECONSTRUCTION ODE of the tangent reconstruction projection
%
% DVKDS = ODETANGENTRECONSTRUCTION(OBJ, S, K, D, VK, VD, P)
%
% Inputs:
%
%   OBJ                     Rod object.
%
%   S                       1x1 scalar path coordinate.
%
%   K                       Reconstruction kinematics structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   D                       Deformation state structure with fields
%                             xi      Ex1
%                             xidot   Ex1
%                             xiddot  Ex1
%
%   VK                      Reconstruction kinematics variation structure with
%                           fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   VD                      Deformation variation state structure with fields
%                             xi      Ex1
%                             xidot   Ex1
%                             xiddot  Ex1
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    Scalar time
%
% Outputs:
%
%   DKDS                    13x(1+K) array of 13x1 change of kinematic state and
%                           13xK change of kinematic state variation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%       * Initial release in V2



%% Parse arguments

% ODETANGENTRECONSTRUCTION(OBJ, S, K, D, VK, VD, P)
narginchk(7, 7);

% ODETANGENTRECONSTRUCTION(___)
% DVKDS = ODETANGENTRECONSTRUCTION(___)
nargoutchk(0, 1);



%% Algorithm

% Change of variation state
dvkds = cat( ...
    1 ...
  , odeTangentZeta(obj, s, k, d, vk, vd, p) ...
  ,  odeTangentEta(obj, s, k, d, vk, vd, p) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
