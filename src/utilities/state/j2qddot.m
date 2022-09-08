function qddot = j2qddot(j)%#codegen
%% J2QDDOT Extract joint velocities from joint state vector
%
% QDDOT = J2QDDOT(J) extracts joint accelerations QDDOT from joint state vector J.
%
% Inputs:
%
%   J                       MxN array of joint states.
%
% Outputs:
%
%   QDDOT                   AxN array of joint acceleration values.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% J2QDDOT(J)
narginchk(1, 1);

% J2QDDOT(___)
% QDDOT = J2QDDOT(___)
nargoutchk(0, 1);



%% Algorithm

qddot = state2acc(j);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
