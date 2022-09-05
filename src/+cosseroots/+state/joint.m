function x = joint(varargin)
%% JOINT
%
% X = JOINT()
%
% X = JOINT(Q)
%
% X = JOINT(Q, QDOT)
%
% X = JOINT(Q, QDOT, QDDOT)
%
% Inputs:
%
%   Q                       JxN array of Jx1 position values over N samples.
%
%   QDOT                    JxN array of Jx1 velocity values over N samples.
%
%   QDDOT                   JxN array of Jx1 acceleration over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             Q       JxN
%                             QDOT    JxN
%                             QDDOT   JxN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-29
% Changelog:
%   2022-07-29
%       * Fix behavior when no arguments are provided: Now, the joint space will
%       be 0x1 dimensional
%   2022-05-02
%       * Initial release

x = robotics.state.joint(varargin{:});

return



%% Parse arguments

% JOINT()
% JOINT(Q)
% JOINT(Q, QDOT)
% JOINT(Q, QDOT, QDDOT)
narginchk(0, 3);

% JOINT(___)
% X = JOINT(___)
nargoutchk(0, 1);

% JOINT()
if nargin < 1
  q     = zeros(0, 1);
  qdot  = zeros(0, 1);
  qddot = zeros(0, 1);
end

% Ensure Q is a column vector
if isvector(q) && ~isempty(q)
  q = q(:);
end

% JOINT(Q)
if nargin < 2 || isempty(qdot)
  qdot = 0 .* q;
end

% JOINT(Q, QDOT)
if nargin < 3 || isempty(qddot)
  qddot = 0 .* q;
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.joint' ...
  , 'q'    , q ...
  , 'qdot' , qdot ...
  , 'qddot', qddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
