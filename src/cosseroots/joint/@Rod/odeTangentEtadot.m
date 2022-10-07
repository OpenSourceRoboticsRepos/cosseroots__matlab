function [A, b] = odeTangentEtadot(obj, s, k, d, vk, vd, p)%#codegen
%% ODETANGENTETADOT ODE of tangent of accelerations
%
% DVETADOTDS = ODETANGENTETADOT(OBJ, S, K, D, VK, VD, P)
%
% [A, B] = ODETANGENTETADOT(___)
%
% Inputs:
%
%   OBJ                     Rod object.
%
%   S                       Nx1 array of path coordinates.
%
%   K                       Forward kinematics, or backward kinematics structure
%                           with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   D                       Deformation state structure with fields
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   VK                      Forward kinematics variation or backward kinematics
%                           variation structure with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   VD                      Deformation variation state structure with fields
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
%   DVETADOTSDS             Description of argument DVETADOTDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%       * Initial release in V2



%% Parse arguments

% ODETANGENTETADOT(OBJ, S, K, D, VK, VD, P)
narginchk(7, 7);

% ODETANGENTETADOT(___)
% DVETADOTDS = ODETANGENTETADOT(___)
% [A, B] = ODETANGENTETADOT(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = obj.Length;

% Extract values from state vectors
% g      = hslice(k, 1, 1:7);
eta    = hslice(k, 1, 8:13);
etadot = hslice(k, 1, 14:19);
xi     = hslice(d, 1, 1:6);
xidot  = hslice(d, 1, 7:12);
% xiddot = hslice(d, 1, 13:18);
% f      = hslice(e, 1, 1:6);
% qa     = hslice(e, 1, 7:size(e, 1));

% vzeta   = hslice(vk, 1, 1:6);
veta    = hslice(vk, 1, 7:12);
vetadot = hslice(vk, 1, 13:18);
vxi     = hslice(vd, 1, 1:6);
vxidot  = hslice(vd, 1, 7:12);
vxiddot = hslice(vd, 1, 13:18);
% vf      = hslice(ve, 1, 1:6);
% vqa     = hslice(ve, 1, 7:size(ve, 1));

% Build matrices for linear ODE
A = -ad(xi);
b = pagemult( ...
      -ad(xidot) ...
    , veta ...
  ) + ...
  + pagemult( ...
      ad(eta) ...
    , vxidot ...
  ) + ...
  + pagemult( ...
      ad(etadot) ...
    , vxi ...
  ) + ...
  + vxiddot;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVETADOTDS = ODETANGENTETADOT(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vetadot) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
