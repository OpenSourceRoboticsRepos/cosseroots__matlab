function q = vj2qdot(vj)%#codegen
%% J2QDOT Extract variation of joint velocities from variation of joint state vector
%
% QDOT = J2QDOT(VJ) extracts variation of joint velocities QDOT from variation
% of joint state vector J.
%
% Inputs:
%
%   VJ                      MxVxN array of variations of joint states.
%
% Outputs:
%
%   QDOT                    LvXxN array of joint velocity values.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VJ2QDOT(VJ)
narginchk(1, 1);

% VJ2QDOT(___)
% QDOT = VJ2QDOT(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states
m = size(vj, 1) / 3;

% And hyper slice to preserve higher dimensions
q = hslice(vj, 1, ceil(m) + (1:floor(m)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
