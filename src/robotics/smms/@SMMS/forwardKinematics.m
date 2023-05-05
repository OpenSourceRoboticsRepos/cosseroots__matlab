function Tee = forwardKinematics(obj, varargin)
%% FORWARDKINEMATICS
%
% TEE = FORWARDKINEMATICS(OBJ)
%
% TEE = FORWARDKINEMATICS(OBJ, Q)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% FORWARDKINEMATICS(OBJ)
% FORWARDKINEMATICS(OBJ, Q)
narginchk(1, 2);

% FORWARDKINEMATICS(___)
% TEE = FORWARDKINEMATICS(___)
nargoutchk(0, 1);

% Build cell array of default arguments merged with given arguments
args = cell(1, 4);
ind = 1;
args(ind(1:(nargin-1))) = varargin;

% Parse arguments to get sane defaults
[q, qdot, qddot] = validateDynamicsInputs(obj, args{:});



%% Algorithm

% Do forward RNEA calculation
[T_, ~, ~] = smms.algorithms.forwardRNEA(obj, q, qdot, qddot);

% Get EE's pose
Tee = T_(:,:,end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
