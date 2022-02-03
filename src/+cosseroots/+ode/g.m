function dgds = g(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot)%#codegen
%% G Differential equation of coordinate transformation with respect to path coordinate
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
%   DGDS                    Description of argument DGDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Update H1 documentation
%       * Move ODE scaling factor `ROD.LENGTH` into each sub-ODE function
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2022-01-18
%       * Split code into two separate functions `ODE_Q` and `ODE_R` for easier
%       re-use of the code with spectral integration
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% G(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT)
narginchk(9, 9);

% G(___)
% DGDS = G(___)
nargoutchk(0, 1);



%% Algorithm

dgds = [ ...
  ... % d Q / d s
  cosseroots.ode.q(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
  ... % d r / d s
  cosseroots.ode.r(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
