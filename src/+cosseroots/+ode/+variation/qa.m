function [A, b] = qa(rod, t, s, Q, r, xi, eta, xidot, etadot, lambda, qa, xiddot, vpsi, vxi, veta, vxidot, vetadot, vxiddot, vlambda, vqa)
%% QA
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   T                       Description of argument T
% 
%   S                       Description of argument S
% 
%   Q                       Description of argument Q
% 
%   R                       Description of argument R
% 
%   XI                      Description of argument XI
% 
%   ETA                     Description of argument ETA
% 
%   XIDOT                   Description of argument XIDOT
% 
%   ETADOT                  Description of argument ETADOT
% 
%   XIDDOT                  Description of argument XIDDOT
% 
%   VPSI                    Description of argument VPSI
% 
%   VXI                     Description of argument VXI
% 
%   VETA                    Description of argument VETA
% 
%   VXIDOT                  Description of argument VXIDOT
% 
%   VETADOT                 Description of argument VETADOT
% 
%   VXIDDOT                 Description of argument VXIDDOT
% 
%   VLAMBDA                 Description of argument VLAMBDA
% 
%   VQA                     Description of argument VQA
%
% Outputs:
%
%   A                       Description of argument A
%
%   B                       Description of argument B
%
%   VR                      Description of argument VR



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release



%% Parse arguments

% QA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, QA, VPSI, VXI, VETA, VXIDOT, VETADOT, VXIDDOT, VLAMBDA, VQA)
narginchk(20, 20);

% [A, B] = QA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L   = rod.Length;
nqe = rod.NQe;

% Build matrices for linear ODE
A = zeros(nqe, nqe, numel(s));
b = permute( ...
    pagemult( ...
        -permute( ...
            pagemult( ...
                rod.B ...
              , cosseroots.basis(rod, s) ...
            ) ...
          , [2, 1, 3] ...
        ) ...
      , permute(vlambda, [1, 3, 2]) ...
    ) ...
  , [1, 3, 2] ...
);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVQADS = QA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(vqa, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
