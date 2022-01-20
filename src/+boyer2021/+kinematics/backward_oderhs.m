function dxds = backward_oderhs(rod, s, x, p)
%% BACKWARD_ODERHS Right-hand side of the path-backward ODE
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   X                   Description of argument X
%
%   P                   Description of argument P
%
% Outputs:
%
%   DX_DS               Description of argument DX_DS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-13
% Changelog:
%   2021-12-13
%       * Out-source components of ODE into separate functions in package's
%       private functions for easier re-use and code de-duplication
%       * Fix `NARGOUTCHK`
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Use `QUATMAT` instead of `QUATMUL` to calculate change of rate of
%       quaternion
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% BACKWARD_ODERHS(ROD, S, X, P)
narginchk(4, 4);

% BACKWARD_ODERHS(___)
% DXDS = BACKWARD_ODERHS(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = rod.L .* [ ...
  boyer2021.ode.g(rod, s, x, p) ; ...
  boyer2021.ode.eta(rod, s, x, p) ; ...
  boyer2021.ode.etadot(rod, s, x, p) ; ...
  boyer2021.ode.lambda(rod, s, x, p) ; ...
  boyer2021.ode.qa(rod, s, x, p) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
