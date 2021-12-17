function dqds = ode_rhs(rod, t, g0, qe, F1, varargin)%#codegen
%% ODE_RHS 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   G0                  Description of argument G0
%
%   QE                  Description of argument QE
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   DQDS                Description of argument DQDS
%
% See also:
%   BOYER2021.STATICS.ODE BOYER2021.STATICS.FSOLVE BOYER2021.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-17
% Changelog:
%   2021-12-17
%       * Add `G0` as function argument
%       * Replace use of `ROD.G0` with argument `G0`
%       * Replace use of `ROD.ETA0DOT` with 0 (zero)
%       * Fix H1 documentation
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

% Zero strain velocities and accelerations
zero_qe = 0 .* qe;
% Zero twist velocities and twist accelerations on proximal end
zero_eta0 = [ 0.0 ; 0.0  ; 0.0  ; 0.0  ; 0.0  ; 0.0 ];

% Calculate generalized strain forces Qc
[~, Qc] = boyer2021.dynamics.idm( ...
    rod...
  , g0 ...              # G0
  , qe ...              # QE
  , zero_eta0 ...       # ETA0
  , zero_qe ...         # QEDOT
  , zero_eta0 ...       # ETA0DOT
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
