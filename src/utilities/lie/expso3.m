function R = expso3(w)%#codegen
%% EXPSO3 Exponential map of vector in so(3)
%
% R = EXPSO3(V) calculates the exponential  map of vector V in so(3).
%
% Inputs:
%
%   V                       3xN array of rotation vectors.
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices associated with
%                           rotation vector on SO(3).



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%     * Initial release



%% Parse arguments

% EXPSO3(W)
narginchk(1, 1);

% EXPSO3(___)
% A = EXPSO3(___)
nargoutchk(0, 1);



%% Algorithm

% Count vectors
nw = size(w, 2);

% Obtain their ceil brackets
[a, b] = abbracket(w);

% Shift A and B into the right shape for multiplication
a = repmat(permute(a, [1, 3, 2]), 3, 3, 1);
b = repmat(permute(b, [1, 3, 2]), 3, 3, 1);

% Obtain skew symmetric matrices
wskew = vec2skew(w);

% And all matrices
R = repmat(eye(3, 3), 1, 1, nw) + ...
    + a .* wskew + ...
    + ( b ./ 2 ) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
