function Qw = Q(w, stol)
%% Q
%
% Inputs:
%
%   W                       Description of argument W
%
% Outputs:
%
%   QW                      Description of argument QW
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% Q(W)
% Q(W, STOL)
narginchk(1, 2);

% Q(___)
% QW = Q(___)
nargoutchk(0, 1);

% Q(@)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nw = size(w, 2);

theta2 = sum(w .^ 2, 1);
wskew = vec2skew(w);

indzero  = isclose(theta2, 0, stol);
nindzero = sum(indzero);

[a,b,c] = lieabc(w, stol);

c1 = ( a - repmat(2, 1, nw) .* b ) ./ theta2;
c2 = ( b - repmat(3, 1, nw) .* c ) ./ theta2;

% Taylor series for singular values
if nindzero > 0
  % Pre-calculate powers of theta^2
  theta2zeropwr = ( theta2(indzero) .^ [0;1;2;3] );
  
  c1(:,indzero) = [ -1 / 12 , +1 /  180 , -1 /  6720 , +1 /  453600 ] * theta2zeropwr;
  c2(:,indzero) = [ -1 / 60 , +1 / 1260 , -1 / 60480 , +1 / 4989600 ] * theta2zeropwr;
  
end

Qw = repmat(permute(c1, [1, 3, 2]), 3, 3, 1) .* wskew + ...
   + repmat(permute(c2, [1, 3, 2]), 3, 3, 1) .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
