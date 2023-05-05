function tau = gravityTorque(obj, varargin)
%% GRAVITYTORQUE
%
% GRAVITYTORQUE(OBJ, Q)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% GRAVITYTORQUE(OBJ, Q)
narginchk(2, 2);

% GRAVITYTORQUE(OBJ, Q)
% TAU = GRAVITYTORQUE(OBJ, Q)
nargoutchk(0, 1);

% Validate input arguments and create defaults
[q, qdot, qddot, fext] = validateDynamicsInputs(obj, varargin{:});



%% Algorithm

% Call the respective dynamics algorithm
tau = smms.algorithms.inverseDynamics( ...
    obj ...
  , q, qdot, qddot ...
  , fext ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
