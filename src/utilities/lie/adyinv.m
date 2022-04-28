function Y = adyinv(ad)%#codegen
%% ADYINV extract vector Y from adjoint matrices.
%
% Y = ADYINV(AD) extracts vector(s) Y from adjoint matrix/matrices AD.
%
% Inputs:
%
%   Y                       6x6xN matrix of adjoint matrices
%                             | skew(W) ,      0  |
%                             | skew(U) , skew(W) |
%
% Outputs:
%
%   AD                      6xN matrix of vectors with columns [ W ; U ].



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-03
%       * Initial release



%% Parse arguments

% ADYINV(Y)
narginchk(1, 1);

% ADYINV(___)
% AD = ADYINV(___)
nargoutchk(0, 1);

% Count number of variables
n = size(ad, 3);



%% Algorithm

Y = zeros(6, n);
Y([1,2,3],:) = skew2vec(ad([1,2,3],[1,2,3],:));
Y([4,5,6],:) = skew2vec(ad([4,5,6],[1,2,3],:));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

