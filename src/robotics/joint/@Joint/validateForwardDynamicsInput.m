function [out1, out2, out3, out4, out5, out6] = validateForwardDynamicsInput(obj, varargin)%#codegen
%% VALIDATEFORWARDDYNAMICSINPUT
% 
% [Q, QDOT, QDDOT_TAU, F1] = VALIDATEFORWARDDYNAMICSINPUT(OBJ)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ, VQDOT)
% 
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ, VQDOT, VQDDOT_VTAU)
%
% Inputs:
%
%   OBJ                     Description of argument OBJ
%
% Outputs:
%
%   OUT1                    Description of argument OUT1
% 
%   OUT2                    Description of argument OUT2
% 
%   OUT3                    Description of argument OUT3
% 
%   OUT4                    Description of argument OUT4
% 
%   OUT5                    Description of argument OUT5
% 
%   OUT6                    Description of argument OUT6



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% VALIDATEFORWARDDYNAMICSINPUT(OBJ)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ, VQDOT)
% VALIDATEFORWARDDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, VQ, VQDOT, VQDDOT_VTAU)
narginchk(1, 7);

% Q = VALIDATEDYNAMICSINPUT(___)
% [Q, QDOT] = VALIDATEDYNAMICSINPUT(___)
% [Q, QDOT, QDDOT_TAU] = VALIDATEDYNAMICSINPUT(___)
% [Q, QDOT, QDDOT_TAU, VQ] = VALIDATEDYNAMICSINPUT(___)
% [Q, QDOT, QDDOT_TAU, VQ, VQDOT] = VALIDATEDYNAMICSINPUT(___)
% [Q, QDOT, QDDOT_TAU, VQ, VQDOT, VQDDOT] = VALIDATEDYNAMICSINPUT(___)
nargoutchk(1, 6);



%% Algorithm

% Local variables
args = varargin;
nin  = numel(args);
nout = nargout;
np   = obj.PositionNumber;
nv   = obj.VelocityNumber;

% Initialize outputs
out1 = obj.HomePosition;
out2 = zeros(nv, 1);
out3 = zeros(nv, 1);
out4 = zeros(np, nv);
out5 = zeros(nv, nv);
out6 = zeros(nv, nv);

% VALIDATEDYNAMICSINPUT(___, Q)
if nin > 0 && nout > 0
  out1 = double(varargin{1});
end

% VALIDATEDYNAMICSINPUT(___, Q, QDOT)
if nin > 1 && nout > 1
  out2 = double(varargin{2});
end

% VALIDATEDYNAMICSINPUT(___, Q, QDOT, QDDOT_TAU)
if nin > 2 && nout > 2
  out3 = double(varargin{3});
end

% VALIDATEDYNAMICSINPUT(___, Q, QDOT, VQ)
if nin > 3 && nout > 3
  out4 = double(varargin{4});
end

% VALIDATEDYNAMICSINPUT(___, Q, QDOT, VQ, VQDOT)
if nin > 4 && nout > 4
  out5 = double(varargin{5});
end

% VALIDATEDYNAMICSINPUT(___, Q, QDOT, VQ, VQDOT, VQDDOT)
if nin > 5 && nout > 5
  out6 = double(varargin{6});
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
