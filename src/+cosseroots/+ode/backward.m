function dxds = backward(rod, s, x, p)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE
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
% Date: 2022-01-26
% Changelog:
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

% BACKWARD(ROD, S, X, P)
narginchk(4, 4);

% BACKWARD(___)
% DXDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
[Qs, rs, etas, etasdot, Ls, Qas] = unbundle(x, 4, 3, 6, 6, 6, -1);

% Split ODE parameters into separate variables
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Calculate strains from generalized coordinates at current path coordinate
[xis, xisdot, xisddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Change of state
dxds = rod.Length .* [ ...
       cosseroots.ode.g(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
     cosseroots.ode.eta(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
  cosseroots.ode.etadot(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
  cosseroots.ode.lambda(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot, Ls) ; ...
      cosseroots.ode.qa(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot, Ls, Qas) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
