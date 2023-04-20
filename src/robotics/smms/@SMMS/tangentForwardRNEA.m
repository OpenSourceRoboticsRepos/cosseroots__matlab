function [Tj, etaj, etajdot, vzetaj, vetaj, vetajdot] = tangentForwardRNEA(obj, varargin)
%% TANGENTFORWARDRNEA
%
% TANGENTFORWARDRNEA(OBJ)
%
% TANGENTFORWARDRNEA(OBJ, Q)
%
% TANGENTFORWARDRNEA(OBJ, Q, QDOT)
%
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT)
%
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ)
%
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT)
%
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
%
% TJ = TANGENTFORWARDRNEA(___)
%
% [TJ, ETAJ] = TANGENTFORWARDRNEA(___)
%
% [TJ, ETAJ, ETAJDOT] = TANGENTFORWARDRNEA(___)
%
% [TJ, ETAJ, ETAJDOT, VZETAJ] = TANGENTFORWARDRNEA(___)
%
% [TJ, ETAJ, ETAJDOT, VZETAJ, VETAJ] = TANGENTFORWARDRNEA(___)
%
% [TJ, ETAJ, ETAJDOT, VZETAJ, VETAJ, VETAJDOT] = TANGENTFORWARDRNEA(___)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% TANGENTFORWARDRNEA(OBJ)
% TANGENTFORWARDRNEA(OBJ, Q)
% TANGENTFORWARDRNEA(OBJ, Q, QDOT)
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT)
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ)
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT)
% TANGENTFORWARDRNEA(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
narginchk(1, 7);

% TJ = TANGENTFORWARDRNEA(___)
% [TJ, ETAJ] = TANGENTFORWARDRNEA(___)
% [TJ, ETAJ, ETAJDOT] = TANGENTFORWARDRNEA(___)
% [TJ, ETAJ, ETAJDOT, VZETAJ] = TANGENTFORWARDRNEA(___)
% [TJ, ETAJ, ETAJDOT, VZETAJ, VETAJ] = TANGENTFORWARDRNEA(___)
% [TJ, ETAJ, ETAJDOT, VZETAJ, VETAJ, VETAJDOT] = TANGENTFORWARDRNEA(___)
nargoutchk(0, 6);

% Validate input arguments and create defaults
[ q,  qdot,  qddot] = validateDynamicsInputs(obj, varargin{1:3});
[vq, vqdot, vqddot] = validateTangentDynamicsInputs(obj, varargin{4:end});



%% Algorithm

[Tj, etaj, etajdot, vzetaj, vetaj, vetajdot] = SMMSAlgorithms.tangentForwardRNEA( ...
    obj ...
  , q, qdot, qddot ...
  , vq, vqdot, vqddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
