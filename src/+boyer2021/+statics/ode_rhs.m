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
% Date: 2021-10-20
% Changelog:
%   2021-10-20
%       * Initial release



%% Do your code magic here

% Calculate generalized external forces Qc
[~, Qc] = boyer2021.idm( ...
    rod...
  , q ...
  , 0 .* q ...
  , 0 .* q ...
  , rod.g0 ...
  , rod.eta0 ...
  , rod.eta0dot ...
  , scl .* rod.F1 ...
);

% Calculate ODE's right-hand side of Dee * dq + Kee * q = -Qc
dqds = -Qc + ...
  - rod.Kee * q;

dqds = (1e-1 * rod.Kee) \ dqds;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
