function etadot = k2etadot(k)%#codegen
%% K2ETADOT Extract body accelerations from kinematics state
%
% ETADOT = K2ETADOT(K) extracts body accelerations ETADOT from kinematics state
% K.
%
% Inputs:
%
%   K                       19xN vector of kinematic states.
%
% Outputs:
%
%   ETADOT                  7xN array of body accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% K2ETADOT(K)
narginchk(1, 1);

% K2ETADOT(___)
% ETA = K2ETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
etadot = hslice(k, 1, [14,15,16,17,18,19]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
