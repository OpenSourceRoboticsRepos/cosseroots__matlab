function adat = adaty(Y)%#codegen
%% ADATY "Anti"-matrix to transpose adjoint of 6-D vector
% 
% This function comes in handy when calculating `ady(Y)^T * V` in case Y is a
% matrix. Then, we can rewrite this as `-adaty(V) * Y` yielding the same result
%
% ADA = ADATY(Y) calculates the anti-matrix of the transpose adjoint matrix ADT
% of vector Y.
%
% Inputs:
%
%   Y                       6xN  vector with columns [ W ; U ].
%
% Outputs:
%
%   ADAT                    6x6xN matrix of adjoint matrix
%                             | skew(-W) , skew(-U) |
%                             | skew(-U) ,       0  |



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-28
% Changelog:
%   2022-04-28
%       * Initial release



%% Parse arguments

% ADATY(Y)
narginchk(1, 1);

% ADATY(___)
% ADA = ADATY(___)
nargoutchk(0, 1);

% Count number of variables
n = size(Y, 2);



%% Algorithm

W = Y([1,2,3],:);
U = Y([4,5,6],:);

adat = zeros(6, 6, n);
adat([1,2,3],[1,2,3],:) = vec2skew(-W);
adat([1,2,3],[4,5,6],:) = vec2skew(-U);
adat([4,5,6],[1,2,3],:) = adat([1,2,3],[4,5,6],:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
