function [out1, out2, out3, out4, out5, out6, out7, out8] = validateBackwardDynamicsInput(obj, varargin)
%% VALIDATETANGENTDYNAMICSINPUTS
%
% [Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_VTAU, VF1] = VALIDATETANGENTDYNAMICSINPUT(OBJ)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU)
% 
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU, VF1)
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
% 
%   OUT7                    Description of argument OUT7
% 
%   OUT8                    Description of argument OUT8



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% VALIDATETANGENTDYNAMICSINPUT(OBJ)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU)
% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU, VF1)
narginchk(1, 9);

% [Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_VTAU, VF1] = VALIDATETANGENTDYNAMICSINPUT(___)
nargoutchk(1, 8);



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
out4 = zeros(6, 1);
out5 = zeros(np, nv);
out6 = zeros(nv, nv);
out7 = zeros(nv, nv);
out8 = zeros(6, nv);

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q)
if nin > 0 && nout > 0
  out1 = double(varargin{1});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT)
if nin > 1 && nout > 1
  out2 = double(varargin{2});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT)
if nin > 2 && nout > 2
  out3 = double(varargin{3});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT, F1)
if nin > 3 && nout > 3
  out4 = double(varargin{4});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT, F1, VQ)
if nin > 4 && nout > 4
  out5 = double(varargin{5});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT, F1, VQ, VQDOT)
if nin > 5 && nout > 5
  out6 = double(varargin{6});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT, F1, VQ, VQDOT,
% VQDDOT)
if nin > 6 && nout > 6
  out7 = double(varargin{7});
end

% VALIDATETANGENTDYNAMICSINPUT(OBJ, Q, QDOT, QDDOT, F1, VQ, VQDOT,
% VQDDOT, VF1)
if nin > 7 && nout > 7
  out8 = double(varargin{8});
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
