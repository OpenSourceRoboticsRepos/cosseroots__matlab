function [out1, out2, out3, out4] = validateDynamicsInputs(obj, varargin)%#codegen
%% VALIDATEDYNAMICSINPUTS
% 
% [Q, QDOT, QDDOT_TAU, FEXT] = VALIDATEDYNAMICSINPUTS(OBJ)
% 
% VALIDATEDYNAMICSINPUTS(OBJ, Q)
% 
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT)
% 
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
% 
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT)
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

% VALIDATEDYNAMICSINPUTS(OBJ, Q)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT)
narginchk(2, 5);

% [Q, QDOT, QDDOT_TAU] = VALIDATEDYNAMICSINPUTS(___)
% [Q, QDOT, QDDOT_TAU, FEXT] = VALIDATEDYNAMICSINPUTS(___)
nargoutchk(3, 4);

prepareObjectForUse(obj);



%% Algorithm

% Local variables
args  = varargin;
nargs = numel(args);
nv    = obj.VelocityNumber;
nb    = obj.NumBody;

% Initialize outputs
out1 = obj.HomePosition;
out2 = zeros(nv, 1);
out3 = zeros(nv, 1);
out4 = zeros(6, nb);

% VALIDATEDYNAMICSINPUTS(___, Q)
if nargs > 0
  out1 = double(varargin{1});
end
nc = size(out1, 2);

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT)
if nargs > 1 && ~isempty(varargin{2})
  out2 = double(varargin{2});
end

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, QDDOT)
% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, TAU)
if nargs > 2 && ~isempty(varargin{3})
  out3 = double(varargin{3});
end

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, QDDOT, FEXT)
% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, TAU, FEXT)
if nargs > 3 && ~isempty(varargin{4})
  out4 = double(varargin{4});
end

% Ensure all arguments have the same size of their last dimension
if size(out2, 2) < nc
  out2 = repmat(out2, [1, nc]);
end

if size(out3, 2) < nc
  out3 = repmat(out3, [1, nc]);
end

if size(out4, 3) < nc
  out4 = repmat(out4, [1, 1, nc]);
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
