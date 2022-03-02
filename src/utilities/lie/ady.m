function ad = ady(Y)%#codegen
%% ADY adjoint matrix of a 6-D vector.
%
% AD = ADY(Y) calculates adjoint matrix AD of vector Y.
%
% Inputs:
%
%   Y                       6xN vector.
%
% Outputs:
%
%   AD                      6x6xN matrix of adjoint matrix.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2021-11-19
%       * Update H1 documentation
%       * Add support for vectorized operations
%   2021-10-07
%       * Initial release



%% Parse arguments

% ADY(Y)
narginchk(1, 1);

% ADY(___)
% AD = ADY(___)
nargoutchk(0, 1);

% Count number of variables
n = size(Y, 2);



%% Algorithm

Y1 = Y([1,2,3],:);
Y2 = Y([4,5,6],:);

ad = zeros(6, 6, n);
ad([1,2,3],[1,2,3],:) = vec2skew(Y1);
ad([4,5,6],[1,2,3],:) = vec2skew(Y2);
ad([4,5,6],[4,5,6],:) = ad([1,2,3],[1,2,3],:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
