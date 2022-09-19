function adt = adyt(Y)%#codegen
%% ADYT Transpose adjoint matrix of a 6-D vector.
%
% ADT = ADYT(Y) calculates transpose adjoint matrix AD of vector Y.
%
% Inputs:
%
%   Y                       6xN vector with columns [ W ; U ].
%
% Outputs:
%
%   ADT                     6x6xN matrix of transposed adjoint operation:
%                             | -skew(W) , -skew(U) |
%                             |       0  , -skew(W) |



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-19
% Changelog:
%   2022-09-19
%       * Rename to `ADYT`
%   2022-04-28
%       * Initial release



%% Parse arguments

% ADYT(Y)
narginchk(1, 1);

% ADYT(___)
% AD = ADYT(___)
nargoutchk(0, 1);

% Count number of variables
n = size(Y, 2);



%% Algorithm

W = Y([1,2,3],:);
U = Y([4,5,6],:);

adt = zeros(6, 6, n);
adt([1,2,3],[1,2,3],:) = vec2skew(-W);
adt([1,2,3],[4,5,6],:) = vec2skew(-U);
adt([4,5,6],[4,5,6],:) = adt([1,2,3],[1,2,3],:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
