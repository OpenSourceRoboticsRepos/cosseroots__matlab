function a = expSO3(v)%#codegen
%% EXPSO3 exponential map of vector in SO3
%
% A = EXPSO3(V) calculates the exponential  map of vector V in SO3.
%
% Inputs:
%
%   V                       3xN vector
%
% Outputs:
%
%   A                       3x3xN array



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%       * Initial release



%% Parse arguments

% EXPSO3(V)
narginchk(1, 1);

% EXPSO3(___)
% A = EXPSO3(___)
nargoutchk(0, 1);



%% Algorithm

% Count vectors
nv = size(v, 2);

% Obtain their ceil brackets
[a, b] = abbracket(v);

% Shift A and B into the right shape for multiplication
a = repmat(permute(a, [1, 3, 2]), 3, 3, 1);
b = repmat(permute(b, [1, 3, 2]), 3, 3, 1);

% Obtain skew symmetric matrices
vskew = vec2skew(v);

% And all matrices
a = repmat(eye(3, 3), 1, 1, nv) + a .* vskew + ( 1 / 2 .* b ) .* pagemult(vskew, vskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
