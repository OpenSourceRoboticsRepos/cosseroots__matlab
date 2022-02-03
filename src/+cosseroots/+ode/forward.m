function dxds = forward(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot)%#codegen
%% FORWARD Right-hand side of the path-forward ODE
%
% DXDS = FORWARD(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT, LS, QAS)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   Q                   Description of argument QS
%
%   RS                  Description of argument RS
%
%   XIS                 Description of argument XIS
%
%   ETAS                Description of argument ETAS
%
%   XISDOT              Description of argument XISDOT
%
%   ETASDOT             Description of argument ETASDOT
%
%   XISDDOT             Description of argument XISDDOT
%
% Outputs:
%
%   DXDS               Description of argument DXDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Move ODE scaling factor `ROD.LENGTH` into each sub-ODE function
%   2022-02-02
%       * Change interface of function to match other ODE functions taking all
%       evaluated entries of the rod kinematics at path S.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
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

% FORWARD(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT)
narginchk(9, 9);

% FORWARD(___)
% DXDS = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = [ ...
       cosseroots.ode.g(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
     cosseroots.ode.eta(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
  cosseroots.ode.etadot(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
