function dqds = ode_rhs(rod, t, q, F1, varargin)%#codegen
%% ODE_RHS 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   Q                   Description of argument Q
%
%   SCL                 Description of argument SCL
%
% Outputs:
%
%   DQDS                Description of argument DQDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-20
%       * Initial release



%% Do your code magic here

% Vector of zeros of size of Q
zeroQ = 0 .* q;

% Calculate generalized external forces Qc
[~, Qc] = boyer2021.idm( ...
    rod...
  , rod.g0 ...          # G0
  , q ...               # Q
  , rod.eta0 ...        # ETA0
  , zeroQ ...           # QDOT
  , rod.eta0dot ...     # ETA0DOT
  , zeroQ ...           # QDDOT
  , F1 ...              # F1
);

% Calculate ODE's right-hand side of Dee * dq + Kee * q = -Qc
dqds = -Qc + ...
      - rod.Kee * q;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
