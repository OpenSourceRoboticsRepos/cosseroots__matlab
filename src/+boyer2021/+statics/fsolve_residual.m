function e = fsolve_residual(rod, qe, g0, F1)%#codegen
%% FSOLVE_RESIDUAL 
%
% FSOLVE_RESIDUAL(ROD, QE, G0, F1)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   QE                  Description of argument QE
%
%   G0                  Description of argument G0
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
% Date: 2022-01-24
% Changelog:
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Change order of arguments from `ROD, G0, QE` to `ROD, QE, G0`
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



%% Parse arguments

% FSOLVE(ROD, QEK, G0)
% FSOLVE(ROD, QEK, G0, F1)
narginchk(3, 4);

% FSOLVE(___)
% E = FSOLVE(___)
nargoutchk(0, 1);

% FSOLVE(ROD, QEK, G0)
if nargin < 4 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end



%% Algorithm

% Vector of zeros of size of QE
zero_qe = 0 .* qe;
zero_eta0 = [ 0.0 ; 0.0  ; 0.0  ; 0.0  ; 0.0  ; 0.0 ];

% Calculate generalized strain forces Qc
[~, Qc] = boyer2021.dynamics.idm( ...
    rod ...
  , g0 ...              # G0
  , qe ...              # QE
  , zero_eta0 ...       # ETA0
  , zero_qe ...         # QEDOT
  , zero_eta0 ...       # ETA0DOT
  , zero_qe ...         # QEDDOT
  , F1 ...              # F1
);

% Residual error
e = rod.GeneralizedStiffnessMatrix * qe + ...
    + Qc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
