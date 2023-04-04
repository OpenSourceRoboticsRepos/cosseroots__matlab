function [out1, out2, out3, out4] = validateTangentDynamicsInputs(obj, varargin)
%% VALIDATETANGENTDYNAMICSINPUTS
%
% [VQ, VQDOT, VQDDOT_VTAU, VFEXT] = VALIDATETANGENTDYNAMICSINPUTS(OBJ)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_TAU)
% 
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_TAU, VFEXT)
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



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% VALIDATETANGENTDYNAMICSINPUTS(OBJ)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_TAU)
% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_TAU, VFEXT)
narginchk(1, 5);

% [VQ, VQDOT, VQDDOT_VTAU] = VALIDATETANGENTDYNAMICSINPUTS(___)
% [VQ, VQDOT, VQDDOT_VTAU, VFEXT] = VALIDATETANGENTDYNAMICSINPUTS(___)
nargoutchk(3, 4);

prepareObjectForUse(obj);



%% Algorithm

% Local variables
args  = varargin;
nargs = numel(args);
nb    = obj.NumBody;
nv    = obj.VelocityNumber;

% Initialize outputs
out1 = zeros(nv, nv);
out2 = zeros(nv, nv);
out3 = zeros(nv, nv);
out4 = zeros(6, nv, nb);

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ)
if nargs > 0 && ~isempty(varargin{1})
  out1 = double(varargin{1});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT)
if nargs > 1 && ~isempty(varargin{2})
  out2 = double(varargin{2});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_VTAU)
if nargs > 2 && ~isempty(varargin{3})
  out3 = double(varargin{3});
end

% VALIDATETANGENTDYNAMICSINPUTS(OBJ, VQ, VQDOT, VQDDOT_VTAU, VFEXT)
if nargs > 3 && ~isempty(varargin{4})
  out4 = double(varargin{4});
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
