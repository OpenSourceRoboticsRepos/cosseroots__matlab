function [Tj, etaj, etajdot] = forwardRNEA(obj, varargin)
%% FORWARDRNEA
%
% FORWARDRNEA(OBJ, Q)
%
% FORWARDRNEA(OBJ, Q, QDOT)
%
% FORWARDRNEA(OBJ, Q, QDOT, QDDOT)
%
% T = FORWARDRNEA(___)
%
% [T, ETA] = FORWARDRNEA(___)
%
% [T, ETA, ETADOT] = FORWARDRNEA(___)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% FORWARDRNEA(OBJ, Q)
% FORWARDRNEA(OBJ, Q, QDOT)
% FORWARDRNEA(OBJ, Q, QDOT, QDDOT)
narginchk(2, 4);

% T = FORWARDRNEA(___)
% [T, ETA] = FORWARDRNEA(___)
% [T, ETA, ETADOT] = FORWARDRNEA(___)
nargoutchk(1, 3);

[q, qdot, qddot] = validateDynamicsInputs(obj, varargin{:});



%% Algorithm

% Step through the Forward Kinematics block
[Tj, etaj, etajdot] = SMMSAlgorithms.forwardRNEA(obj, q, qdot, qddot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
