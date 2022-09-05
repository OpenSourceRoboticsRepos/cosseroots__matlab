function vetadot = vk2etadot(vk)%#codegen
%% VK2ETADOT Extract variation of body accelerations from kinematics state variation
%
% VETADOT = VK2ETADOT(VK) extracts variation of body accelerations ETADOT from
% kinematic variation state VK.
%
% Inputs:
%
%   VK                      13xVxN or 19xVxN vector of kinematic states.
%
% Outputs:
%
%   ETA                     6xVxN array of variation of body accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VK2ETADOT(K)
narginchk(1, 1);

% VK2ETADOT(___)
% VETADOT = VK2ETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
vetadot = hslice(vk, 1, [13,14,15,16,17,18]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
