function o = JointState(pos, vel, acc)%#codegen
%% JOINTSTATE
%
% Inputs:
%
%   POS                     PxN array of joint generalized positions.
%
%   VEL                     VxN array of joint generalized velocities.
%
%   ACC                     VxN array of joint generalized accelerations.
%
% Outputs:
%
%   O                       Description of argument O



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-20
% Changelog:
%   2022-09-20
%       * Initial release



%% Parse arguments

% JOINTSTATE()
% JOINTSTATE(POS)
% JOINTSTATE(POS, VEL)
% JOINTSTATE(POS, VEL, ACC)
narginchk(0, 3);

% JOINTSTATE(___)
% O = JOINTSTATE(___)
nargoutchk(0, 1);

if nargin < 1 || isempty(pos)
  pos = zeros(0, 1);
end

if nargin < 2 || isempty(vel)
  vel = 0 .* pos;
end

if nargin < 3 || isempty(acc)
  acc = 0 .* vel;
end



%% Algorithm

o = KinematicState(pos, vel, acc, 'JointState');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
