function dxvkds = backward(s, xk, xvk, xd, xvd, p)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE of variations
%
% DXDS = BACKWARD(S, XK, XVK, XD, XVD, P)
%
% Inputs:
%
%   S                       1x1 scalar path coordinate.
%
%   XK                      Backward kinematics structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                             lambda  6x1
%                             qa      Ex1
%
%   XVK                     Backward kinematics variation structure with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%                             lambda  6x1
%                             qa      Ex1
%
%   XD                      Deformation state structure with fields
%                             xi      Ex1
%                             xidot   Ex1
%                             xiddot  Ex1
%
%   XVD                     Deformation variation state structure with fields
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
%   DXDS                    (25+E)x(1+K) array of (25+E)x1 change of kinematic
%                           state and (25+E)xK change of kinematic state
%                           variation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Initial release



%% Parse arguments

% BACKWARD(S, XK, XVK, XD, XVD, P)
narginchk(6, 6)

% BACKWARD(___)
% DXDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

dxvkds = [ ...
  ... % 6x1
    cosseroots.ode.variation.zeta(s, xk, xvk, xd, xvd, p) ; ...
  ... % 6x1
     cosseroots.ode.variation.eta(s, xk, xvk, xd, xvd, p) ; ...
  ... % 6x1
  cosseroots.ode.variation.etadot(s, xk, xvk, xd, xvd, p) ; ...
  ... % 6x1
  cosseroots.ode.variation.lambda(s, xk, xvk, xd, xvd, p) ; ...
  ... % Ex1
      cosseroots.ode.variation.qa(s, xk, xvk, xd, xvd, p) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
