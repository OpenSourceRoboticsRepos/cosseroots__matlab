function [A, b] = eta(s, xk, xd, xvk, xvd, p)%#codegen
%% ETA Variation of twists
%
% DVETADS = ETA(S, XK, XD, XVK, XVD, P)
%
% [A, B] = ETA(___)
%
% Inputs:
%
%   S                       1xN array of path coordinates.
%
%   XK                      Reconstruction kinematics, forward kinematics, or
%                           backward kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   XD                      Deformation state structure with fields
%                             xi      ExNsize(xvk.zeta, 2) > 1
%                             xidot   ExN
%                             xiddot  ExN
%
%   XVK                     Reconstruction kinematics variation, forward
%                           kinematics variation, or backward kinematics
%                           variation structure with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   XVD                     Deformation variation state structure with fields
%                             xi      ExVxN
%                             xidot   ExVxN
%                             xiddot  ExVxN
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    Scalar time
%
% Outputs:
%
%   A                       Description of argument A
%
%   B                       Description of argument B
%
%   DVETADS                 Description of argument DVETADS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-26
% Changelog:
%   2022-07-26
%       * Unify order of arguments of all `KINEMATICS` and `VARIATION` functions
%       to receive kinematics, deformation, and possibly effort states
%       (respectively their variations thereof) as arguments
%   2022-04-21
%       * Initial release



%% Parse arguments

% ETA(S, XK, XD, XVK, XVD, P)
narginchk(6, 6);

% ETA(___)
% DVETADS = ETA(___)
% [A, B] = ETA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = p.rod.Length;

% Build matrices for linear ODE
A = -ady(xd.xi);
b = pagemult(ady(xk.eta), xvd.xi) + ...
  + xvd.xidot;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVETADS = ETA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, xvk.eta) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
