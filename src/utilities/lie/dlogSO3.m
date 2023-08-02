function Dw = dlogSO3(R, stol)
%% DLOGSO3
%
% DLOGSO3(R) = INV(DEXPSO3(LOGSO3(R)))
%
% Inputs:
%
%   R                       Description of argument R
%
% Outputs:
%
%   DW                      Description of argument DW
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% DLOGSO3(W)
% DLOGSO3(W, STOL)
narginchk(1, 2);

% DLOGSO3(__)
% DR = DLOGSO3(__)
nargoutchk(0, 1);

% DLOGSO3(W)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nR = size(R, 3);

w = logSO3(R, stol);

[a,b,c] = lieabc(w, stol);

wskew = vec2skew(w);

c1 = repmat(0.5, 1, nR);
c2 = ( b - repmat(2, 1, nR) .* c ) ./ ( repmat(2, 1, nR) .* a );

Dw = repmat(eye(3, 3), 1, 1, nR) + ...
   - repmat(permute(c1, [1, 3, 2]), 3, 3, 1) .* wskew + ...
   + repmat(permute(c2, [1, 3, 2]), 3, 3, 1) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
