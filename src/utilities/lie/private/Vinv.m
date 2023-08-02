function Vinvw = Vinv(w, stol)
%% VINV
%
% VINVW = VINV(W)
%
% Inputs:
%
%   W                       Description of argument W
%
% Outputs:
%
%   W                       Description of argument W
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% VINV(W)
% VINV(W, STOL)
narginchk(1, 2);

% VINV(___)
% W = VINV(___)
nargoutchk(0, 1);

% VINV(W)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nw = size(w, 2);

[a,b,~] = lieabc(w, stol);

wskew    = vec2skew(w);
theta2   = sum(w .^ 2, 1);
indzero  = isclose(theta2, 0, stol);
nindzero = sum(indzero);

c1 = repmat(0.5, 1, nw);
c2 = ones(1, nw) ./ theta2 .* ( ones(1, nw) - a ./ ( repmat(2, 1, nw) .* b ) );

% Taylor series for singular values
if nindzero > 0
  c2(:,indzero) = [ +1 / 12 , +1 / 720 , +1 / 30240 , +1 / 1209600 ] * ( theta2(indzero) .^ [0;1;2;3] );
  
end

Vinvw = repmat(eye(3, 3), 1, 1, nw) + ...
      - repmat(permute(c1, [1, 3, 2]), 3, 3, 1) .* wskew + ...
      + repmat(permute(c2, [1, 3, 2]), 3, 3, 1) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
