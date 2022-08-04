function [A, b] = qa(s, xk, xd, xf, vxk, vxd, vxf, p)%#codegen
%% QA
%
% DVQADS = QA(S, XK, XD, XF, VXK, VXD, VXF, P)
%
% [A, B] = QA(___)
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
%   DVQADS                  Description of argument DVQADS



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

% QA(S, XK, XD, XF, VXK, VXD, VXF, P)
narginchk(8, 8);

% QA(___)
% DVQADS = QA(___)
% [A, B] = QA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
rod = p.rod;
L   = rod.Length;
nqe = rod.NQe;

% Build matrices for linear ODE
A = zeros(nqe, nqe, numel(s));
b = pagemult( ...
    permute( ...
        pagemult( ...
            -rod.B ...
          , cosseroots.basis(rod, s) ...
        ) ...
      , [2, 1, 3] ...
    ) ...
  , vxf.f ...
);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVQADS = QA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, vxf.qa) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
