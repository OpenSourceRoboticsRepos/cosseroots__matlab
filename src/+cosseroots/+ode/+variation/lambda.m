function [A, b] = lambda(s, k, d, e, vk, vd, ve, p)%#codegen
%% LAMBDA Variation of internal stresses
%
% DVLAMBDADS = LAMBDA(S, K, D, E, VK, VD, VE, P)
%
% [A, B] = LAMBDA(___)
%
% Inputs:
%
%   S                       1xN array of path coordinates.
%
%   K                       Backward kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   D                       Deformation state structure with fields
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   E                       Efforts structure with fields
%                             f       6xN
%                             qa      6xN
%
%   VK                      Backward kinematics variation structure with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   VD                      Deformation variation structure with fields
%                             xi      ExVxN
%                             xidot   ExVxN
%                             xiddot  ExVxN
%
%   VE                      Efforts variation structure with fields
%                             f       6xVxN
%                             qa      6xVxN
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
%   DVLAMBDADS              Description of argument DVLAMBDADS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Simplify variable names of arguments passed
%   2022-08-04
%       * Rename arguments VK and XVE to VXK and VXE, respectively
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

% LAMBDA(S, K, D, E, VK, VD, VE, P)
narginchk(8, 8);

% LAMBDA(___)
% DVLAMBDADS = LAMBDA(___)
% [A, B] = LAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
rod = p.rod;
L = rod.Length;
M = rod.SpatialInertiaMatrix;

% Extract variables from states
g      = state2pos(k);
eta    = state2vel(k);
% etadot = state2acc(k);
xi     = state2pos(d);
% xidot  = state2vel(d);
% xiddot = state2acc(d);
f      = force2inertial(e);
% qa     = force2actuation(e);

vzeta   = state2pos(vk);
veta    = state2vel(vk);
vetadot = state2acc(vk);
vxi     = state2pos(vd);
% vxidot  = state2vel(vd);
% vxiddot = state2acc(vd);
vf      = force2inertial(ve);
% vqa     = force2actuation(ve);

% Distributed forces along rod in some frame
 fd = value(rod.DistributedForces, s, p.time, k);
vfd = variation(rod.DistributedForces, s, p.time, k, vk);
% Transform into body coordinates?
if rod.DistributedForces.IsGlobal
   fd = robotics.force.transform( fd, quat2tform(tform2quat(g)));
  vfd = permute(robotics.force.transform(permute(vfd, [1, 3, 2]), quat2tform(tform2quat(g))), [1, 3, 2]);
end

% Build matrices for linear ODE
A = permute(ady(xi), [2, 1, 3]);
b = pagemult(M, vetadot) + ...
  - pagemult(permute(ady(eta), [2, 1, 3]), pagemult(M, veta)) + ...
  - pagemult(-permute(adaty(M * eta), [2, 1, 3]), veta) + ... - transpose(ady(veta)) * M * eta
  + pagemult(-permute(adaty(f), [2, 1, 3]), vxi) + ... +transpose(ady(vxi)) * f
  - ( pagemult(permute(-adaty(fd), [2, 1, 3]), ang2twist(twist2ang(vzeta))) + vfd );

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vf) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
