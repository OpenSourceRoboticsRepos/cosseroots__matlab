function [xq, vxq] = validateInputForwardRNEA(obj, varargin)%#codegen
%% VALIDATEINPUTFORWARDRNEA
% 
% VALIDATEINPUTFORWARDRNEA(OBJ, XQ)
% 
% VALIDATEINPUTFORWARDRNEA(OBJ, XQ, VXQ)
% 
% XQ = VALIDATEINPUTFORWARDRNEA(OBJ, ___)
% 
% [XQ, VXQ] = VALIDATEINPUTFORWARDRNEA(OBJ, ___)
% 
% Inputs:
%
%   OBJ                     Description of argument OBJ



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% VALIDATEINPUTFORWARDRNEA(OBJ)
% VALIDATEINPUTFORWARDRNEA(OBJ, XQ)
% VALIDATEINPUTFORWARDRNEA(OBJ, XQ, VXQ)
narginchk(1, 3);

% XQ = VALIDATEINPUTFORWARDRNEA(___)
% [XQ, VXQ] = VALIDATEINPUTFORWARDRNEA(___)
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

% VALIDATEINPUTFORWARDRNEA(___, XQ)
if nargs > 0 && nout > 0
  in  = args{1};
  nin = numel(in);
  for ix = 1:3
    if ix <= nin && ~isempty(in{ix})
      xq{ix} = double(in{ix});
    end
  end
end

% VALIDATEINPUTFORWARDRNEA(___, XQ, VXQ)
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
