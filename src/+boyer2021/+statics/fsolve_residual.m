function e = fsolve_residual(rod, g0, qe, F1)%#codegen
%% FSOLVE_RESIDUAL 
%
% FSOLVE_RESIDUAL(ROD, G0, QE, F1)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   QE                  Description of argument QE
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   E                   Description of argument E
%
% See also:
%   BOYER2021.STATICS.FSOLVE BOYER2021.STATICS.ODE BOYER2021.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-17
% Changelog:
%   2021-12-17
%       * Add `G0` as function argument
%       * Replace use of `ROD.G0` with argument `G0`
%       * Replace use of `ROD.ETA0` with 0 (zero)
%       * Replace use of `ROD.ETA0DOT` with 0 (zero)
%       * Update H1 documentation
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

% Vector of zeros of size of QE
zero_qe = 0 .* qe;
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

% Residual error
e = rod.Kee * qe + ...
    + Qc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
