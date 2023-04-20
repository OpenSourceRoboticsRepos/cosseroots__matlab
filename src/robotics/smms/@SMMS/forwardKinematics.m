function Tee = forwardKinematics(obj, varargin)
%% FORWARDKINEMATICS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% FORWARDKINEMATICS(OBJ)
% FORWARDKINEMATICS(OBJ, Q)
narginchk(1, 2);

% FORWARDKINEMATICS(___)
% TEE = FORWARDKINEMATICS(___)
nargoutchk(0, 1);



%% Algorithm

[q, ~, ~] = validateDynamicsInputs(obj, varargin{:});

T_ = forwardRNEA(obj, q);
Tee = T_(:,:,end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
