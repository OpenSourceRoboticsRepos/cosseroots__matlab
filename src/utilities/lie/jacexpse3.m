function y = jacexpse3(v, d, stol)%#codegen
%% JACEXPSE3
%
% M = JACEXPSE3(V, D)
%
% M = JACEXPSE3(V, D, STOL)
%
% Inputs:
%
%   V                       3xN array of rotation vectors.
%
%   D                       3xN array of displacement vectors.
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   M                       6xN array of tangent on SE(3) associated with V and
%                           D.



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
%     * Initial release



%% Parse arguments

% JACEXPSE3(V, D)
% JACEXPSE3(V, D, STOL)
narginchk(2, 3);

% JACEXPSE3(___)
% A = JACEXPSE3(___)
nargoutchk(0, 1);

% JACEXPSE3(V, D)
if nargin < 3 || isempty(stol)
  stol = 1e-6;
end



%% Algorithm

% Calculate A-B-bracket of rotation and direction
[a, b, cb] = abbracket(v, d);

nv = size(v, 2);
% Norm of each vector V
vn = vecnorm(v, 2, 1);
% Square of norm of each vector V
vn2 = vn .* vn;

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
    + ( vd ./ vn2 ) .* ( ( b - a ) .* vskew + ...
    + ( ( b ./ 2 ) - ( 3 * ( 1 - a ) ./ vn2 ) ) .* pagemult(vskew, vskew) );

% Handle singular i.e., close-to-zero vectors
c(:,:,indsing) = 0;
% Then calculate all matrices
tc = tb + c;

tso3_v = jacexpso3(v);

% Build output
y = zeros(6, 6, nv);
y(1:3,1:3,:) = tso3_v;
y(4:6,1:3,:) = tc;
y(4:6,4:6,:) = tso3_v;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
