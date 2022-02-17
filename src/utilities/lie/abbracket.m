function [a, b, cb] = abbracket(u, v, stol)%#codegen
%% ABBRACKET
%
% [A, B] = ABBRACKET(U)
%
% [___, CB] = ABBRACKET(U, V)
%
% [___] = ABBRACKET(___, STOL)
%
% Inputs:
%
%   U                       Description of argument U
% 
%   V                       Description of argument V
%
% Outputs:
%
%   A                       Description of argument A
% 
%   B                       Description of argument B
% 
%   CB                      Description of argument CB



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-17
% Changelog:
%   2022-02-17
%     * Perform singularity check with `ISCLOSE(___, 0)` rather than
%     `ISSINGULAR` as the latter excludes 0 from being checked
%   2022-02-16
%       * Initial release



%% Parse arguments

% ABBRACKET(U)
% ABBRACKET(U, V)
% ABBRACKET(U, V, STOL)
narginchk(1, 3);

% [A, B] = ABBRACKET(___)
% [A, B, CB] = ABBRACKET(___)
nargoutchk(2, 3);

% ABBRACKET(U)
if nargin < 2
  v = [];
end

% ABBRACKET(U, V)
if nargin < 3 || isempty(stol)
  stol = 1e-6;
end

% [A, B, CB] = ABBRACKET(___)
calc_bracket = ~(isempty(v) || nargout < 3);



%% Algorithm

% Count number of vectors
nu = size(u, 2);

% Norm of first vector
un = sqrt(sum(u .^ 2, 1));
% Square of norm of first vector
un2 = un .^ 2;

a = sin(un) ./ un;
b = 2 * ( 1 - cos(un) ) ./ un2;

% Where vector U is singular i.e., almost zero
indsing = isclose(un, 0, stol);

un2sing = un2(indsing);
a(indsing) = 1 - un2sing ./ 6;
b(indsing) = 1 - un2sing ./ 12;

% [A, B, CB] = ALPHA_BETA_BRACKET(___)
if calc_bracket
  if size(v, 2) < nu
    v = repmat(v, 1, nu);
  end
  
  uskew = vec2skew(u);
  vskew = vec2skew(v);
  
  cb = pagemult(uskew, vskew) + pagemult(vskew, uskew);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
