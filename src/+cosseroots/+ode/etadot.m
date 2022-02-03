function detadotds = etadot(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot)%#codegen
%% ETADOT
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
%
%   QS                      Description of argument QS
%
%   RS                      Description of argument RS
%
%   XIS                     Description of argument XIS
%
%   ETAS                    Description of argument ETAS
%
%   XISDOT                  Description of argument XISDOT
%
%   ETASDOT                 Description of argument ETASDOT
%
%   XISDDOT                 Description of argument XISDDOT
%
% Outputs:
%
%   DETADOTDS               Description of argument DETADOTDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% ETADOT(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT)
narginchk(9, 9);

% ETADOT(___)
% DETADTDS = ETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Pre-calculate adjoint matrices
adxis    = ady(xis);
adxisdot = ady(xisdot);

% Change of state
detadotds = rod.Length * ( ...
  - adxis * etasdot + ...
  - adxisdot * etas + ...
  + xisddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
