function T = expse3(V, stol)%#codegen
%% EXPSE3 exponential mapping of a vector on se(3)
%
% T = EXPSE3(V) calculates the exponential mapping of vector V in se(3)
%
% T = EXPSE3(V STOL) uses singularity tolerance STOL to determine values of
% vector V being singular i.e., of close-to-zero norm.
%
% Inputs:
%
%   V                       6xN array of vectors in se(3)
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   T                       4x4xN array of exponential mappings in SE(3)
%
% References:
%   Eathen Eade 2017 - Lie Groups for 2D and 3D Transformations.
%   https://ethaneade.com/lie.pdf
%
% See also:
%   LOGSE3 EXPSO3 LOGSO3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-01-30
% Changelog:
%   2023-01-30
%     * Change function declaration to be consistent with LOGSE3 i.e., accepting
%     a single argument V that must be a vecotr in IR^6
%   2022-03-01
%     * Update H1 documentation
%     * Fix call to wrong-cased function `TSO3`
%   2022-02-16
%     * Initial release



%% Parse arguments

% EXPSE3(V)
% EXPSE3(V, STOL)
narginchk(1, 2);

% EXPSE3(___)
% V = EXPSE3(___)
nargoutchk(0, 1);

% EXPSE3(V)
if nargin < 2
  stol = [];
end



%% Algorithm

% Count vectors
nv = size(V, 2);

% Split entries into angular and linear parts
[v, d] = twist2cart(V);

% Build matrices
T = zeros(4, 4, nv);
T(1:3,1:3,:) = expso3(v);
T(1:3,4,:)   = pagemult(VSO3(v, stol), permute(d, [1, 3, 2]));
T(4,4,:)     = ones(1, 1, nv);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
