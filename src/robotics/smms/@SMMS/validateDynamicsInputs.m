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


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
