function eta = k2eta(k)%#codegen
%% K2ETA Extract body velocities from kinematics state
%
% ETA = K2ETA(K) extracts body velocities ETA from kinematics state K.
%
% Inputs:
%
%   K                       13xN or 19xN vector of kinematic states.
%
% Outputs:
%
%   ETA                     7xN array of body velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% K2ETA(K)
narginchk(1, 1);

% K2ETA(___)
% ETA = K2ETA(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
eta = hslice(k, 1, [8,9,10,11,12,13]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
