function [A, b] = lambda(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, lambda, vpsi, vxi, veta, vxidot, vetadot, vxiddot, vlambda)
%% LAMBDA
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

% LAMBDA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, VPSI, VXI, VETA, VXIDOT, VETADOT, VXIDDOT, VLAMBDA)
narginchk(18, 18);

% [A, B] = LAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
M = rod.MassMatrix;

% Variation of distributed forces
vfb = cosseroots.forces.variation.distributed(rod, t, s, tform(Q, r), eta, vpsi, veta);

% Build matrices of linear ODE
A = permute(ady(xi), [2, 1, 3]);
b = M * vetadot + ...
  + permute( ...
      pagemult( ...
          permute( ...
              -ady(veta) ...
            , [2, 1, 3] ...
          ) ...
        , permute( ...
            M * eta ...
          , [1, 3, 2] ...
        ) ...
      ) ...
    , [1, 3, 2] ...
  ) + ...
  + permute( ...
      pagemult( ...
          permute( ...
              -ady(eta) ...
            , [2, 1, 3] ...
          ) ...
        , permute( ...
            M * veta ...
          , [1, 3, 2] ...
        ) ...
      ) ...
    , [1, 3, 2] ...
  ) + ...
  - vfb + ...
  + permute( ...
      pagemult( ...
          permute(ady(vxi), [2, 1,3 ]) ...
        , permute( ...
            lambda ...
          , [1, 3, 2] ...
        ) ...
      ) ...
    , [1, 3, 2] ...
  );

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DVLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(vlambda, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
