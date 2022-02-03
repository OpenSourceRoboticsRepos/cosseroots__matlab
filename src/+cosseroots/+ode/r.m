function drds = r(rod, s, Qs, rs, xis, etas, xisdot, etasdot, xisddot)%#codegen
%% R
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
%   DRDS                    Description of argument DRDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2022-01-18
%       * Initial release



%% Parse arguments

% R(ROD, S, QS, RS, XIS, ETAS, XISDOT, ETASDOT, XISDDOT)
narginchk(9, 9);

% R(___)
% DGDS = R(___)
nargoutchk(0, 1);



%% Algorithm

% Quaternion to rotation matrix
Rs = quat2rotm(Qs);

% Extract linear strains
[~, Gs] = unbundle(xis, 3, 3);

% Change of state
drds = rod.Length * ( ...
  Rs * Gs ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
