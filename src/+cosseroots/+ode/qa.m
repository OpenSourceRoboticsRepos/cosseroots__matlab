function dqads = qa(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot, lambdas, qas)%#codegen
%% QA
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
%   QAS                     Description of argument QAS
%
% Outputs:
%
%   DQADS                   Description of argument DQADS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%       * Rename argument `LS` to `LAMBDAS`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-13
%       * Initial release



%% Parse arguments

% QA(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT, LAMBDAS, QAS)
narginchk(11, 11);

% QA(___)
% DQADS = QA(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dqads = rod.Length * ( ...
  -transpose(rod.B * cosseroots.basis(rod, s)) * lambdas ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
