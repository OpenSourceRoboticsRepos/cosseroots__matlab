function dqds = ode_rhs(rod, t, qe, F1, varargin)%#codegen
%% ODE_RHS 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   QE                  Description of argument QE
%
%   SCL                 Description of argument SCL
%
% Outputs:
%
%   DQDS                Description of argument DQDS
%
% See also:
%   BOYER2021.STATICS.ODE BOYER2021.STATICS.FSOLVE BOYER2021.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-14
% Changelog:
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-20
%       * Initial release



%% Algorithm

% Vector of zeros of size of QE
zero_qe = 0 .* qe;

% Calculate generalized external forces Qc
[~, Qc] = boyer2021.dynamics.idm( ...
    rod...
  , rod.g0 ...          # G0
  , qe ...              # QEs
  , rod.eta0 ...        # ETA0
  , zero_qe ...         # QEDOT
  , rod.eta0dot ...     # ETA0DOT
  , zero_qe ...         # QEDDOT
  , F1 ...              # F1
);

% Calculate ODE's right-hand side of Dee * dqe + Kee * qe = -Qc
dqds = -Qc + ...
      - rod.Kee * qe;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
