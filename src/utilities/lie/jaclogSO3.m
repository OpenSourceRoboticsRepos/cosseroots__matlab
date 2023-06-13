function jy = jaclogSO3(R, stol)
%% JACLOGSO3
%
% Inputs:
%
%   R                       3x3xN array of rotation matrices.
% 
%   STOL                    Scalar tolerance at which to consider LOGSOE(R) to
%                           be the identity rotation.
%
% Outputs:
%
%   JY                      3x3xN array of Jacobian of logarithmic map on SO(3).
%
% See also:
%   LOGSO3 JACLOGSE3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% JACLOGSO3(R)
% JACLOGSO3(R, STOL)
narginchk(1, 2);

% JACLOGSO3(___)
% JY = JACLOGSO3(___)
nargoutchk(0, 1);

% JACLOGSO3(T)
if nargin < 2 || isempty(stol)
  stol = [];
end



%% Algorithm

% Count number of rotation matrices
nr = size(R, 3);

% Calculate logSO3 of rotation matrix and its norms
theta  = logSO3(R, stol);
thetan = vecnorm(theta, 2, 1);

% Pre-calculate some multiple times used entries
e   = repmat(theta ./ repmat(thetan, 3, 1, 1), 1, 1, nr);
ete = permute(e, [1, 3, 2]) .* permute(e, [3, 1, 2]);

% Build Jacobian of logSO3 in vectorized form
jy = ete + ...
    + repmat(thetan ./ repmat(2, 1, nr) ./ tan(thetan ./ 2), 3, 1, nr) .* ( repmat(eye(3, 3), 1, 1, nr) - ete ) + ...
    - vec2skew(theta) ./ repmat(2, 3, 3, nr);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
