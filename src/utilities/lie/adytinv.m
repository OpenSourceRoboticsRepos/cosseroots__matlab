function Y = adytinv(adt)%#codegen
%% ADYTINV extract vector Y from adjoint matrices.
%
% Y = ADYTINV(AD) extracts vector(s) Y from transpose adjoint matrix/matrices
% ADT.
%
% Inputs:
%
%   Y                       6x6xN matrix of adjoint matrices
%                             | -skew(W) , -skew(U) |
%                             |       0  , -skew(W) |
%
% Outputs:
%
%   AD                      6xN matrix of vectors with columns [ W ; U ].



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-19
% Changelog:
%   2022-09-19
%       * Rename to `ADYTINV`
%   2022-04-28
%       * Initial release



%% Parse arguments

% ADYTINV(Y)
narginchk(1, 1);

% ADYTINV(___)
% AD = ADYTINV(___)
nargoutchk(0, 1);

% Count number of variables
n = size(adt, 3);



%% Algorithm

Y = zeros(6, n);
Y([1,2,3],:) = -skew2vec(adt([1,2,3],[1,2,3],:));
Y([4,5,6],:) = -skew2vec(adt([1,2,3],[4,5,6],:));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

