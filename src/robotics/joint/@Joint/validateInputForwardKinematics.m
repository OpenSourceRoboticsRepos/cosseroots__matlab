function [xq, vxq] = validateInputForwardKinematics(obj, varargin)%#codegen
%% VALIDATEINPUTFORWARDKINEMATICS
% 
% VALIDATEINPUTFORWARDKINEMATICS(OBJ, XQ)
% 
% VALIDATEINPUTFORWARDKINEMATICS(OBJ, XQ, VXQ)
% 
% XQ = VALIDATEINPUTFORWARDKINEMATICS(OBJ, ___)
% 
% [XQ, VXQ] = VALIDATEINPUTFORWARDKINEMATICS(OBJ, ___)
% 
% Inputs:
%
%   OBJ                     Description of argument OBJ
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% VALIDATEINPUTFORWARDKINEMATICS(OBJ)
% VALIDATEINPUTFORWARDKINEMATICS(OBJ, XQ)
% VALIDATEINPUTFORWARDKINEMATICS(OBJ, XQ, VXQ)
narginchk(1, 3);

% XQ = VALIDATEINPUTFORWARDKINEMATICS(___)
% [XQ, VXQ] = VALIDATEINPUTFORWARDKINEMATICS(___)
nargoutchk(1, 2);



%% Algorithm

% Local variables
args  = varargin;
nargs = numel(args);
nout  = nargout;
np    = obj.PositionNumber;
nv    = obj.VelocityNumber;

% Initialize outputs
xq = { ...
    configurationHome(obj) ...
  , zeros(nv, 1) ...
  , zeros(nv, 1) ....
};
vxq = { ...
    zeros(np, nv) ...
  , zeros(nv, nv) ...
  , zeros(nv, nv) ...
};

% VALIDATEINPUTFORWARDKINEMATICS(___, XQ)
if nargs > 0 && nout > 0
  in  = args{1};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      xq{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTFORWARDKINEMATICS(___, XQ, VXQ)
if nargs > 1 && nout > 1
  in  = args{2};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      vxq{ix} = double(in{ix});
    end
  end
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
