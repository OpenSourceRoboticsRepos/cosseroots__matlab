function a = tSE3(v, d, stol)%#codegen
%% TSE3
%
% Inputs:
%
%   V                       Description of argument V
%
% Outputs:
%
%   A                       Description of argument A



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%     * Minor code improvements
%   2022-02-18
%     * Fix capitalization of function name in source code
%   2022-02-17
%     * Perform singularity check with `ISCLOSE(___, 0)` rather than
%     `ISSINGULAR` as the latter excludes 0 from being checked
%   2022-02-16
%       * Initial release



%% Parse arguments

% TSE3(V, D)
% TSE3(V, D, STOL)
narginchk(2, 3);

% TSE3(___)
% A = TSE3(___)
nargoutchk(0, 1);

% TSE3(V, D)
if nargin < 3 || isempty(stol)
  stol = 1e-6;
end



%% Algorithm

[a, b, cb] = abbracket(v, d);

nv = size(v, 2);
% Square of norm of each vector V
vn2 = sum(v .^ 2, 1);
% Norm of each vector V
vn = sqrt(vn2);

% Pre-calculate some skew-symmetric matrices
dskew = vec2skew(d);
vskew = vec2skew(v);

% Shift vectors into third dimension
a = permute(a, [1, 3, 2]);
b = permute(b, [1, 3, 2]);
vd = permute(dot(v, d, 1), [1, 3, 2]);
vn2 = permute(vn2, [1, 3, 2]);

% Find indices of vectors being singular i.e., close to zero
indsing = isclose(vn, 0, stol);

% Common coefficient to all values
tb = - ( b ./ 2 ) .* dskew;
% Relative 
c = ( ( 1 - a ) ./ vn2 ) .* cb + ...
      + ( vd ./ vn2 ) .* ( ( b - a ) .* vskew + ( ( b ./ 2 ) - ( 3 * ( 1 - a ) ./ vn2 ) ) .* pagemult(vskew, vskew) );
% Set C equal to 0 where norm of V is almost 0
c(:,:,indsing) = 0;
% Then calculate all matrices
tc = tb + c;

tso3_v = tso3(v);

a = zeros(6, 6, nv);
a([1,2,3],[1,2,3],:) = tso3_v;
a([4,5,6],[1,2,3],:) = tc;
a([4,5,6],[4,5,6],:) = tso3_v;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
