function qdot = j2qdot(j)%#codegen
%% J2QDOT Extract joint velocities from joint state vector
%
% QDOT = J2QDOT(J) extracts joint velocities QDOT from joint state vector J.
%
% Inputs:
%
%   J                       MxN array of joint states.
%
% Outputs:
%
%   QDOT                    VxN array of joint velocity values.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% J2QDOT(J)
narginchk(1, 1);

% J2QDOT(___)
% QDOT = J2QDOT(___)
nargoutchk(0, 1);



%% Algorithm

qdot = state2vel(j);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
