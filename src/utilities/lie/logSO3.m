function v = logSO3(a, stol)%#codegen
%% LOGSO3
%
% Inputs:
%
%   A                       Description of argument A
%
% Outputs:
%
%   V                       Description of argument V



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
%       * Initial release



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

% Trace over pages
tr = a(1,1,:) + a(2,2,:) + a(3,3,:);

% Rotation angle associated with rotation matrix
theta = permute(acos( 0.5 .* ( tr - 1 ) ), [1, 3, 2]);

% Rotation vector associated with rotation matrix
v = ( theta ./ ( 2 .* sin(theta) ) ) .* skew2vec(a - permute(a, [2, 1, 3]));

% Set singular rotation vectors to 0
v(:,isclose(theta, 0, stol)) = 0;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
