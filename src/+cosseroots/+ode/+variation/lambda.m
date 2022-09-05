function [A, b] = lambda(s, k, d, f, vk, vd, vf, p)%#codegen
%% LAMBDA Variation of internal stresses
%
% DVLAMBDADS = LAMBDA(S, K, VK, F, VF, D, VD, P)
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
%   F                       Efforts structure with fields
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
%   VF                      Efforts variation structure with fields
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

% LAMBDA(S, K, D, F, VK, VD, VF, P)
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

% Build matrices for linear ODE
A = permute(ady(d.xi), [2, 1, 3]);
b = pagemult(M, vk.etadot) + ...
  - pagemult(permute(ady(k.eta), [2, 1, 3]), pagemult(M, vk.eta)) + ...
  + pagemult(adaty(M * k.eta), vk.eta) + ...
  - pagemult(adaty(f.f), vd.xi) + ...
  - variation(rod.DistributedForces, rod, s, p.time, k, vk);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vf.f) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
