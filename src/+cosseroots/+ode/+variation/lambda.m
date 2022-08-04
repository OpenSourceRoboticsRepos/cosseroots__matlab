function [A, b] = lambda(s, xk, xd, xf, vxk, vxd, vxf, p)%#codegen
%% LAMBDA Variation of internal stresses
%
% DVLAMBDADS = LAMBDA(S, XK, VXK, XF, VXF, XD, VXD, P)
%
% [A, B] = LAMBDA(___)
%
% Inputs:
%
%   S                       1xN array of path coordinates.
%
%   XK                      Backward kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   XD                      Deformation state structure with fields
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   XF                      Efforts structure with fields
%                             f       6xN
%                             qa      6xN
%
%   VXK                     Backward kinematics variation structure with fields
%                             zeta    6x(6+E)xN
%                             eta     6x(6+E)xN
%                             etadot  6x(6+E)xN
%
%   VXD                     Deformation variation structure with fields
%                             xi      Ex(6+E)xN
%                             xidot   Ex(6+E)xN
%                             xiddot  Ex(6+E)xN
%
%   VXF                     Efforts variation structure with fields
%                             f       6x(6+E)xN
%                             qa      6x(6+E)xN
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

% LAMBDA(S, XK, XD, XF, VXK, VXD, VXF, P)
narginchk(8, 8);

% LAMBDA(___)
% DVLAMBDADS = LAMBDA(___)
% [A, B] = LAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
rod = p.rod;
L = rod.Length;
M = rod.MassMatrix;

% Distributed forces along path
fd = cosseroots.forces.distributed(rod, p.time, s, xk.g, xk.eta);

% Build matrices for linear ODE
A = permute(ady(xd.xi), [2, 1, 3]);
b = pagemult(M, vxk.etadot) + ...
  - pagemult(permute(ady(xk.eta), [2, 1, 3]), pagemult(M, vxk.eta)) + ...
  + pagemult(adaty(M * xk.eta), vxk.eta) + ...
  - pagemult(adaty(xf.f), vxd.xi) + ...
  + pagemult(adaty(fd), vxk.zeta .* [ 1 ; 1 ; 1 ; 0 ; 0 ; 0 ]) ;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vxf.f) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
