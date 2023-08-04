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
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% VALIDATEDYNAMICSINPUTS(OBJ)
% VALIDATEDYNAMICSINPUTS(OBJ, Q)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
% VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, FEXT)
narginchk(1, 5);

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
in1 = configurationHome(obj);
in2 = zeros(nv, 1);
in3 = zeros(nv, 1);
in4 = zeros(6, nb);

% VALIDATEDYNAMICSINPUTS(___, Q)
if nargs > 0 && ~isempty(varargin{1})
  in1 = double(varargin{1});
end

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT)
if nargs > 1 && ~isempty(varargin{2})
  in2 = double(varargin{2});
end

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, QDDOT)
% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, TAU)
if nargs > 2 && ~isempty(varargin{3})
  in3 = double(varargin{3});
end

% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, QDDOT, FEXT)
% VALIDATEDYNAMICSINPUTS(___, Q, QDOT, TAU, FEXT)
if nargs > 3 && ~isempty(varargin{4})
  in4 = double(varargin{4});
end

% Count number of columns of all inputs and find the largest colum number
szo = [ size(in1, 2) , size(in2, 2) , size(in3, 2) , size(in4, 3) ];
nc = max(szo);

% Ensure all arguments have the same size of their last dimension
out1 = padarray(in1, [ 0 , nc - szo(1) ], 'replicate', 'post');
out2 = padarray(in2, [ 0 , nc - szo(2) ], 'replicate', 'post');
out3 = padarray(in3, [ 0 , nc - szo(3) ], 'replicate', 'post');
out4 = padarray(in4, [ 0 , nc - szo(4) ], 'replicate', 'post');


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
