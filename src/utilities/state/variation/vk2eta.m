function veta = vk2eta(vk)%#codegen
%% VK2ETA Extract variation of body velocities from kinematics state variation
%
% VETA = VK2ETA(VK) extracts variation of body velocities ETA from kinematic
% variation state VK.
%
% Inputs:
%
%   VK                      13xVxN or 19xVxN vector of kinematic states.
%
% Outputs:
%
%   ETA                     6xVxN array of variation of body velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VK2ETA(K)
narginchk(1, 1);

% VK2ETA(___)
% ETA = VK2ETA(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
veta = hslice(vk, 1, [7,8,9,10,11,12]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
