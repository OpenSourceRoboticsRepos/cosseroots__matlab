function DR = dexpso3(w, stol)
%% DEXPSO3
%
% Inputs:
%
%   W                       Description of argument W
%
% Outputs:
%
%   DR                      Description of argument DR
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% DEXPSO3(W)
% DEXPSO3(W, STOL)
narginchk(1, 2);

% DEXPSO3(___)
% DR = DEXPSO3(___)
nargoutchk(0, 1);

% DEXPSO3
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nw = size(w, 2);

[a,b,c] = lieabc(w, stol);

wskew = vec2skew(w);

DR = repmat(permute(a, [1, 3, 2]), 3, 3, 1) .* repmat(eye(3, 3), 1, 1, nw) + ...
   + repmat(permute(b, [1, 3, 2]), 3, 3, 1) .* wskew + ...
   + repmat(permute(c, [1, 3, 2]), 3, 3, 1) .* ( repmat(permute(w, [1, 3, 2]), 1, 3, 1) .* repmat(permute(w, [3, 1, 2]), 3, 1, 1) );


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
