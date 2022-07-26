function [A, b] = qa(s, xk, xd, xf, xvk, xvd, xvf, p)%#codegen
%% QA
%
% DVQADS = QA(S, XK, XD, XF, XVK, XVD, XVF, P)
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
%   XVK                     Backward kinematics variation structure with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   XVD                     Deformation variation structure with fields
%                             xi      ExVxN
%                             xidot   ExVxN
%                             xiddot  ExVxN
%
%   XVF                     Efforts variation structure with fields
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
%   DVQADS                  Description of argument DVQADS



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

% QA(S, XK, XD, XF, XVK, XVD, XVF, P)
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
  , xvf.f ...
);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVQADS = QA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = pagemult(A, xvf.qa) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
