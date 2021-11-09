function e = fsolve_residual(rod, F1, qe)
%% FSOLVE_RESIDUAL 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   QE                  Description of argument QE
%
% Outputs:
%
%   E                   Description of argument E



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-20
% Changelog:
%   2021-10-20
%       * Initial release



%% Do your code magic here


[~, Qc] = boyer2021.idm( ...
  rod...
  , qe ...
  , 0 .* qe ...
  , 0 .* qe ...
  , rod.g0 ...
  , rod.eta0 ...
  , rod.eta0dot ...
  , F1 ...
);

e = rod.Kee * qe + Qc;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
