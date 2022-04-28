function [A, b] = eta(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, vpsi, vxi, veta, vxidot, vetadot, vxiddot)
%% ETA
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

% ETA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, VPSI, VXI, VETA, VXIDOT, VETADOT, VXIDDOT)
narginchk(16, 16);

% [A, B] = ETA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;

% Build matrices for linear ODE
A = -ady(xi);
b = permute( ...
      pagemult( ...
          -ady(vxi) ...
        , permute( ...
            eta ...
          , [1, 3, 2] ...
        ) ...
      ) ...
    , [1, 3, 2] ...
  ) + ...
  + vxidot;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVETADS = ETA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(veta, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
