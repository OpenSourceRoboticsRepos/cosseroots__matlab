function dlambdads = lambda(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot, lambdas)%#codegen
%% LAMBDA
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
%   LAMBDAS                 Description of argument LAMBDAS
%
% Outputs:
%
%   DLAMBDADS               Description of argument DLAMBDADS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%       * Rename argument `LS` to `LAMBDAS`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%       * Replace `BOYER2021.FORCES.EXTERNAL` by `BOYER2021.FORCES.DISTRIBUTED`
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-17
%       * Revert positive sign of $\bar{F}$ to negative sign to match paper and
%       to match consideration of the rod
%   2021-12-15
%       * Introduce `BOYER2021.FORCES.EXTERNAL` into ODE to better handle
%       external forces on the rod at all points of S
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% LAMBDA(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT, LAMBDAS)
narginchk(10, 10);

% LAMBDA(___)
% DLAMBDADS = LAMBDA(___)
nargoutchk(0, 1);



%% Algorithm

% Unpack state vector into separate variables
gs = cart2tform(quat2rotm(Qs), rs);

% Split ODE parameters into separate variables
% M = unbundle(p, [6, 6]);
M = rod.MassMatrix;

% Pre-calculate adjoint matrices
adxis  = ady(xis);
adetas = ady(etas);

% Change of state
dlambdads = rod.Length * ( ...
  + transpose(adxis) * lambdas + ...
  + M * etasdot + ...
  - transpose(adetas) * M * etas + ...
  - cosseroots.forces.distributed(rod, s, gs, etas) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
