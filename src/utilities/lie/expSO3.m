function ew = expSO3(w)%#codegen
%% EXPSO3 exponential map of vector in SO3
%
% A = EXPSO3(W) calculates the exponential  map of vector W in SO3.
%
% Inputs:
%
%   W                       3xN vector.
%
% Outputs:
%
%   A                       3x3xN array.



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
nv = size(w, 2);

% Norm of vector
wn_ = sum(w .^ 2, 1);
% Set norms of singular vectors to 1
wn_(isclose(wn_, 0)) = 1;
% Create 3x3xN array of all vector norms for codegen
wn = repmat(permute(wn_, [1, 3, 2]), [3, 3, 1]);

% Obtain skew symmetric matrices
wskew = vec2skew(w);

% Rodrigue's formula
E = repmat(eye(3, 3), 1, 1, nv);
ew = E + ...
    + ( sin(wn) ./ wn ) .* wskew + ...
    + ( E - cos(wn) ) ./ ( wn .^ 2 ) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
