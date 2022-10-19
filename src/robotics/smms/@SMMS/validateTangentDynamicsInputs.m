function [out1, out2, out3, out4, out5, out6, out7, out8] = validateTangentDynamicsInputs(obj, varargin)
%% VALIDATETANGENTDYNAMICSINPUTS
%
% [Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_VTAU, VFEXT] = VALIDATETANGENTDYNAMICSINPUTS(OBJ)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_TAU)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_TAU, VFEXT)
%
% Inputs:
%
%   OBJ                     SMMS object.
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

% VALIDATETANGENTDYNAMICSINPUTS(OBJ)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_TAU)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_TAU, VFEXT)
narginchk(1, 9);

% [Q, QDOT, QDDOT_TAU, FEXT, VQ, VQDOT, VQDDOT_VTAU, VFEXT] = VALIDATETANGENTDYNAMICSINPUTS(___)
nargoutchk(8, 8);



%% Algorithm

% Local variables
args  = varargin;
nargs = numel(args);
nb    = obj.NumBody;
np    = obj.PositionNumber;
nv    = obj.VelocityNumber;

% Initialize outputs
out1 = obj.HomePosition;
out2 = zeros(nv, 1);
out3 = zeros(nv, 1);
out4 = zeros(6, nb);
out5 = zeros(np, nv);
out6 = zeros(nv, nv);
out7 = zeros(nv, nv);
out8 = zeros(6, nv, nb);

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q)
if nargs > 0 && ~isempty(varargin{1})
  out1 = double(varargin{1});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT)
if nargs > 1 && ~isempty(varargin{2})
  out2 = double(varargin{2});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT)
if nargs > 2 && ~isempty(varargin{3})
  out3 = double(varargin{3});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT, FEXT)
if nargs > 3 && ~isempty(varargin{4})
  out4 = double(varargin{4});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT, FEXT, VQ)
if nargs > 4 && ~isempty(varargin{5})
  out5 = double(varargin{5});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT)
if nargs > 5 && ~isempty(varargin{6})
  out6 = double(varargin{6});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT,
% VQDDOT)
if nargs > 6 && ~isempty(varargin{7})
  out7 = double(varargin{7});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT, FEXT, VQ, VQDOT,
% VQDDOT, VFEXT)
if nargs > 7 && ~isempty(varargin{8})
  out8 = double(varargin{8});
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
