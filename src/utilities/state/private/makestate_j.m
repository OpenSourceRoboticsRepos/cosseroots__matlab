function j = makestate_j(q, qdot, qddot)%#codegen
%% MAKESTATE_J
%
% J = MAKESTATE_J(Q) makes a joint state with generalized joint positions Q
% and zero joint velocities QDOT and zero joint accelerations QDDOT.
%
% J = MAKESTATE_J(Q, QDOT) sets joints velocities to QDOT.
%
% J = MAKESTATE_J(Q, QDOT, QDDOT) sets joint accelerations to QDDOT.
%
% J = MAKESTATE_J([ Q ; QDOT ; QDDOT ], true) simply copies the input to
% the output assuming it in the right size.
%
% Inputs:
%
%   Q                       PxN array of joint position values.
% 
%   QDOT                    RxN array of joint velocity values.
% 
%   QDDOT                   RxN array of joint acceleration values.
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

% MAKESTATE_J(Q)
% MAKESTATE_J(Q, QDOT)
% MAKESTATE_J(Q, QDOT, QDDOT)
narginchk(1, 3);

% MAKESTATE_J(___)
% J = MAKESTATE_J(___)
nargoutchk(0, 1);

% MAKESTATE_J([ Q ; QDOT ; QDDOT ], [])
% MAKESTATE_J([ Q ; QDOT ; QDDOT ], TRUE)
if nargin == 2 && ( isempty(qdot) || ( islogical(qdot) && qdot ) )
  j = q;
  
  return
  
end

% MAKESTATE_J()
if nargin < 1 || isempty(q)
  q = zeros(0, 1);
end

% Ensure Q is a column vector
if isvector(q)
  q = reshape(q, [], 1);
end

% MAKESTATE_J(Q)
if nargin < 2 || isempty(qdot)
  qdot = 0 .* q;
end

% MAKESTATE_J(Q, QDOT)
if nargin < 3 || isempty(qddot)
  qddot = 0 .* qdot;
end

% Build state vector
j = cat(1, q, qdot, qddot);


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
