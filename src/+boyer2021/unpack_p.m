function [M, q, qdot, qddot] = unpack_p(p)%#codegen
%% UNPACK_P 
%
% Inputs:
%
%   P                   Description of argument P
%
% Outputs:
%
%   M                   Description of argument M
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-21
% Changelog:
%   2021-10-21
%       * Add `narginchk` and `nargoutchk`
%   2021-10-07
%       * Initial release



%% Parse arguments

% [M, Q, QDOT, QDDOT] = UNPACK_P(P)
narginchk(1, 1);

% [M, Q, QDOT, QDDOT] = UNPACK_P(P)
nargoutchk(4, 4);



%% Unpack

% Count number of generalized coordinates
numq = (numel(p) - 36) / 3;

% Mass matrix
M = reshape(p(1:36), 6, 6);

idxQ = 1:numq;

% Generalized strain coordinates
q     = p(36 +               idxQ);
% Generalized strain velocities
qdot  = p(36 + numq +        idxQ);
% Generalized strain accelerations
qddot = p(36 + numq + numq + idxQ);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
