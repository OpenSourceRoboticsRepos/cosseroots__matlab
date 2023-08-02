function R = expso3(w, stol)
%% EXPSO3
%
% R = EXPSO3(W)
%
% Inputs:
%
%   W                       3xN array of vectors in so(3) representing an
%                           angular quantity.
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices in SO(3) associated
%                           with W.
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% EXPSO3(W)
% EXPSO3(W, STOL)
narginchk(1, 2);

% R = EXPSO3(___)
nargoutchk(0, 1);

% EXPSO3(W)
if nargin < 2 || isempty(stol)
  stol = [];
end



%% Algorithm

nw = size(w, 2);

[a,b,~] = lieabc(w, stol);

wskew = vec2skew(w);

R = repmat(eye(3, 3), 1, 1, nw) + ...
  + repmat(permute(a, [1, 3, 2]), 3, 3, 1) .* wskew + ...
  + repmat(permute(b, [1, 3, 2]), 3, 3, 1) .* pagemult(wskew, wskew);

end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
