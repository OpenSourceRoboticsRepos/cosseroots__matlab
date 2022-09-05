function dvkds = backward(s, k, d, e, vk, vd, ve, p)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE of variations
%
% DVKDS = BACKWARD(S, K, D, E, VK, VD, VE, P)
%
% Inputs:
%
%   S                       1x1 scalar path coordinate.
%
%   K                       Backward kinematics structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   D                       Deformation state structure with fields
%                             xi      Ex1
%                             xidot   Ex1
%                             xiddot  Ex1
%
%   E                       Effort state structure with fields
%                             f       6x1
%                             qa      Qx1
%
%   VK                      Backward kinematics variation structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VD                      Deformation variation state structure with fields
%                             xi      ExV
%                             xidot   ExV
%                             xiddot  ExV
%
%   VE                      Effort variation state structure with fields
%                             f       6xV
%                             qa      QxV
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    Scalar time
%
% Outputs:
%
%   DVKDS                    (25+E)x(1+K) array of (25+E)x1 change of kinematic
%                           state and (25+E)xK change of kinematic state
%                           variation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Simplify variable names of arguments passed
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-07-26
%       * Unify order of arguments of all `KINEMATICS` and `VARIATION` functions
%       to receive kinematics, deformation, and possibly effort states
%       (respectively their variations thereof) as arguments
%   2022-05-02
%       * Initial release



%% Parse arguments

% BACKWARD(S, K, D, E, VK, VD, VE, P)
narginchk(8, 8)

% BACKWARD(___)
% DVKDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

dvkds = [ ...
  ... % 6x1
    cosseroots.ode.variation.zeta(s, k, d, vk, vd, p) ; ...
  ... % 6x1
     cosseroots.ode.variation.eta(s, k, d, vk, vd, p) ; ...
  ... % 6x1
  cosseroots.ode.variation.etadot(s, k, d, vk, vd, p) ; ...
  ... % 6x1
  cosseroots.ode.variation.lambda(s, k, d, e, vk, vd, ve, p) ; ...
  ... % Ex1
      cosseroots.ode.variation.qa(s, k, d, e, vk, vd, ve, p) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
