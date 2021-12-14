function e = fsolve_residual(rod, qek, F1)
%% FSOLVE_RESIDUAL 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   
%
%   QEK                 Description of argument QEK
%
% Outputs:
%
%   E                   Description of argument E
%
% See also:
%   BOYER2021.STATICS.FSOLVE BOYER2021.STATICS.ODE BOYER2021.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-14
% Changelog:
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-20
%       * Initial release



%% Algorithm

zero_qe = 0 .* qek;

% Call IDM to calculate generalized strain forces
[~, Qc] = boyer2021.dynamics.idm( ...
    rod...
  , rod.g0 ...          # G0
  , qek ...             # QE
  , rod.eta0 ...        # ETA0
  , zero_qe ...         # QEDOT
  , rod.eta0dot ...     # ETA0DOT
  , zero_qe ...         # QEDDOT
  , F1 ...              # F1
);

% Residual error
e = rod.Kee * qek + Qc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
