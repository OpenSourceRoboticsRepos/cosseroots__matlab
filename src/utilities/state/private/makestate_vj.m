function vj = makestate_vj(vq, vqdot, vqddot)%#codegen
%% MAKESTATE_VJ
%
% VJ = MAKESTATE_VJ(VQ) makes a joint variation state with generalized joint
% position variations VQ and zero joint velocity variations VQDOT and zero joint
% acceleration variation VQDDOT.
%
% VJ = MAKESTATE_VJ(VQ, VQDOT) sets joints velocity variations to VQDOT.
%
% VJ = MAKESTATE_VJ(VQ, VQDOT, VQDDOT) sets joint acceleration variations to
% VQDDOT.
%
% VJ = MAKESTATE_VJ([ VQ ; QDOT ; QDDOT ], true) simply copies the input to
% the output assuming it in the right size.
%
% Inputs:
%
%   Q                       PxVxN array of joint position variations.
% 
%   QDOT                    RxVxN array of joint velocity variations.
% 
%   QDDOT                   RxVxN array of joint acceleration variations.
%
% Outputs:
%
%   J                       (P+2R)xN array of joint states.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Initial release



%% Parse arguments

% MAKESTATE_VJ(VQ)
% MAKESTATE_VJ(VQ, VQDOT)
% MAKESTATE_VJ(VQ, VQDOT, VQDDOT)
narginchk(1, 3);

% MAKESTATE_VJ(___)
% J = MAKESTATE_VJ(___)
nargoutchk(0, 1);

% MAKESTATE_VJ([ VQ ; VQDOT ; VQDDOT ], [])
% MAKESTATE_VJ([ VQ ; VQDOT ; VQDDOT ], TRUE)
if nargin == 2 && ( isempty(vqdot) || ( islogical(vqdot) && vqdot ) )
  vj = vq;
  
  return
  
end

% MAKESTATE_VJ()
if nargin < 1 || isempty(vq)
  vq = zeros(0, 1);
end

% Ensure Q is a column vector
if isvector(vq)
  vq = reshape(vq, [], 1);
end

% MAKESTATE_VJ(Q)
if nargin < 2 || isempty(vqdot)
  vqdot = 0 .* vq;
end

% MAKESTATE_VJ(Q, QDOT)
if nargin < 3 || isempty(vqddot)
  vqddot = 0 .* vqdot;
end

% Build state vector
vj = cat(1, vq, vqdot, vqddot);


end


function [fflag, args, nargs] = flagcheck(varargin)
%% FLAGCHECK


fflag = false;

args = varargin;
nargs = nargin();

if nargs > 1 && islogical(args{1})
  fflag = args{1};
  args(1) = [];
  nargs = nargs - 1;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
