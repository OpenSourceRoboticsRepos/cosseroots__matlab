function vzeta = vk2zeta(vx)%#codegen
%% VK2ZETA Extract variation of body transformation from kinematics variation state
%
% VZETA = VK2ZETA(VK) extracts body velocities ETA from kinematics state
% variation VX.
%
% Inputs:
%
%   VX                      13xVxN or 19xVxN vector of kinematic states.
%
% Outputs:
%
%   VZETA                   6xVxN array of variation of body transformation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VK2ZETA(X)
narginchk(1, 1);

% VK2ZETA(___)
% VZETA = VK2ZETA(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
vzeta = hslice(vx, 1, [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
