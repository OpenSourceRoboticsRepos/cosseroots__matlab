function q = vj2qddot(vj)%#codegen
%% J2QDDOT Extract variation of joint velocities from variation of joint state vector
%
% QDDOT = J2QDDOT(VJ) extracts variation of joint accelerations QDDOT from
% variation of joint state vector VJ.
%
% Inputs:
%
%   VJ                      MxVxN array of variations of joint states.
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

% VJ2QDDOT(VJ)
narginchk(1, 1);

% VJ2QDDOT(___)
% QDDOT = VJ2QDDOT(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states
m = size(vj, 1) / 3;

% And hyper slice to preserve higher dimensions
q = hslice(vj, 1, ceil(m) + floor(m) + (1:floor(m)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
