function Vw = V(w, stol)
%% V
%
% VW = V(W) calculates the 3x3 matrix V.
%
% Inputs:
%
%   W                       3xN array of angular vectors in so(3).
%
% Outputs:
%
%   W                       3x3xN array of se(3) -> SE(3) rotation matrix V.
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% V(W)
% V(W, STOL)
narginchk(1, 2);

% W = V(___)
nargoutchk(0, 1);

% V(W)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nw = size(w, 2);

[~,b,c] = lieabc(w, stol);

wskew = vec2skew(w);

Vw = repmat(eye(3, 3), 1, 1, nw) + ...
   + repmat(permute(b, [1, 3, 2]), 3, 3, 1) .* wskew + ...
   + repmat(permute(c, [1, 3, 2]), 3, 3, 1) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
