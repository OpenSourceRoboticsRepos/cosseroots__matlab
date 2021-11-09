function p = pack_p(rod, q, qdot, qddot)%#codegen
%% PACK_P 
%
% Inputs:
%
%   M                   Description of argument M
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT
%
% Outputs:
%
%   P                   Description of argument P



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-02
% Changelog:
%   2021-11-02
%       * Initial release



%% Parse arguments

% PACK_P(ROD, Q, QDOT, QDDOT)
narginchk(4, 4);

% PACK_P(___)
% P = PACK_P(___)
nargoutchk(0, 1);



%% Do your code magic here

p = pack(rod.M, q, qdot, qddot);

% p = [ ...
%   rod.M(:) ; ...
%   q ; ...
%   qdot ; ...
%   qddot ; ...
% ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
