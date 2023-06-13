function w = logSO3(R, stol)%#codegen
%% LOGSO3
%
% W = LOGSO3(R)
%
% W = LOGSO3(R, STOL)
%
% Inputs:
%
%   R                       3x3xN array of SO3 rotation matrices.
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   V                       3xN array of rotation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-17
%     * Perform singularity check with `ISCLOSE(___, 0)` rather than
%     `ISSINGULAR` as the latter excludes 0 from being checked
%   2022-02-16
%     * Initial release



%% Parse arguments

% LOGSO3(A)
% LOGSO3(A, STOL)
narginchk(1, 2);

% LOGSO3(___)
% V = LOGSO3(___)
nargoutchk(0, 1);

% LOGSO3(A)
if nargin < 2 || isempty(stol)
  stol = 1e-6;
end



%% Algorithm

% Count rotation matrices
nr = size(R, 3);

% Trace over pages
tr = permute(R(1,1,:) + R(2,2,:) + R(3,3,:), [1, 3, 2]);
indPosOne = isclose(abs(tr - 3), 0, stol);
indNegOne = isclose(abs(tr + 1), 0, stol);

% Rotation angle associated with rotation matrix
theta = acos(limit(( tr - 1 ) ./ 2, -1, 1));
indSing = isclose(theta, 0, stol);

% Rotation vector associated with rotation matrix
w = ( theta ./ ( 2 .* sin(theta) ) ) .* skew2vec(R - permute(R, [2, 1, 3]));

% Identity rotation matrices for each rotation matrix
I = repmat(eye(3, 3), 1, 1, nr);

%%% Handle cases of degenerate rotation matrices
% Identity rotation matrix
w(:,indPosOne) = 0;
% Case of +/- pi or +/i 3pi rotation
[mx, k] = max(permute(cat(1, R(1,1,:), R(2,2,:), R(3,3,:)), [1, 3, 2]), [], 1);
w(:,indNegOne) = pi * ( R(:,k(indNegOne),indNegOne) + I(:,k(indNegOne),indNegOne) ) ./ sqrt(2 .* ( 1 + mx(:,indNegOne) ) );
% Very small rotations
w(:,indSing) = 0;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
