function [A, b] = eta(s, xk, xd, vxk, vxd, p)%#codegen
%% ETA Variation of twists
%
% DVETADS = ETA(S, XK, XD, VXK, VXD, P)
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
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   VXK                     Reconstruction kinematics variation, forward
%                           kinematics variation, or backward kinematics
%                           variation structure with fields
%                             zeta    6x(6+E)xN
%                             eta     6x(6+E)xN
%                             etadot  6x(6+E)xN
%
%   VXD                     Deformation variation state structure with fields
%                             xi      Ex(6+E)xN
%                             xidot   Ex(6+E)xN
%                             xiddot  Ex(6+E)xN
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
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-07-27
%       * Update H1 documentation: specify that the number of variations equals
%       (6+E)
%   2022-07-26
%       * Unify order of arguments of all `KINEMATICS` and `VARIATION` functions
%       to receive kinematics, deformation, and possibly effort states
%       (respectively their variations thereof) as arguments
%   2022-04-21
%       * Initial release



%% Parse arguments

% ETA(S, XK, XD, VXK, VXD, P)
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
b = pagemult(ady(xk.eta), vxd.xi) + ...
  + vxd.xidot;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVETADS = ETA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vxk.eta) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
