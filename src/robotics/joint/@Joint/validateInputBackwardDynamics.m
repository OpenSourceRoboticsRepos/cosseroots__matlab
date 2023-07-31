function [x1, xq, F1, vx1, vxq, vF1] = validateInputBackwardDynamics(obj, varargin)%#codegen
%% VALIDATEINPUTBACKWARDDYNAMICS
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1, VXQ)
% 
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1, VXQ, VF1)
%
% X1 = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% [X1, XQ] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% [X1, XQ, F1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% [X1, XQ, F1, VX1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% [X1, XQ, F1, VX1, VXQ] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% [X1, XQ, F1, VX1, VXQ, VF1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
%
% Inputs:
%
%   OBJ                     Description of argument OBJ
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% VALIDATEINPUTBACKWARDDYNAMICS(OBJ)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1, VXQ)
% VALIDATEINPUTBACKWARDDYNAMICS(OBJ, X1, XQ, F1, VX1, VXQ, VF1)
narginchk(1, 7);

% X1 = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
% [X1, XQ] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
% [X1, XQ, F1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
% [X1, XQ, F1, VX1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
% [X1, XQ, F1, VX1, VXQ] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
% [X1, XQ, F1, VX1, VXQ, VF1] = VALIDATEINPUTBACKWARDDYNAMICS(OBJ, ___)
nargoutchk(1, 6);



%% Algorithm

% Local variables
args  = varargin;
nargs = numel(args);
nout  = nargout;
np    = obj.PositionNumber;
nv    = obj.VelocityNumber;

% Initialize outputs
x1 = { ...
    tformzeros() ...
  , zeros(6, 1) ...
  , zeros(6, 1) ...
};
xq = { ...
    configurationHome(obj) ...
  , zeros(nv, 1) ...
  , zeros(nv, 1) ....
};
F1 = zeros(6, 1);
vx1 = { ...
    zeros(6, nv) ...
  , zeros(6, nv) ...
  , zeros(6, nv) ...
};
vxq = { ...
    zeros(np, nv) ...
  , zeros(nv, nv) ...
  , zeros(nv, nv) ...
};
vF1 = zeros(6, nv);

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1)
if nargs > 0 && nout > 0
  in  = args{1};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      x1{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1, XQ)
if nargs > 1 && nout > 1
  in  = args{2};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      xq{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1, XQ, F1)
if nargs > 2 && nout > 2
  if ~isempty(args{3})
    F1 = double(args{3});
  end
end

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1, XQ, F1, VX1)
if nargs > 3 && nout > 3
  in  = args{4};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      vx1{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1, XQ, VX1, VQ)
if nargs > 4 && nout > 4
  in  = args{5};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      vxq{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTBACKWARDDYNAMICS(___, X1, XQ, F1, VX1, VQ, VF1)
if nargs > 5 && nout > 5
  if ~isempty(args{6})
    vF1 = double(args{6});
  end
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
