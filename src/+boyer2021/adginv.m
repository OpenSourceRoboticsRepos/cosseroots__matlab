function adi = adginv(p, R)%#codegen
%% ADGINV 
%
% ADI = ADGINV(P, R)
%
% Inputs:
%
%   P                   3xN vector of positions.
%
%   R                   3x3xN vector of rotations.
%
% Outputs:
%
%   AD                  6x6xN array of inverse adjoint transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-19
% Changelog:
%   2021-11-19
%       * Update H1 documentation
%       * Rename argument `R` (position) to `P`
%       * Add support for vectorized operations
%   2021-10-07
%       * Initial release



%% Parse arguments

% ADGINV(P, R)
narginchk(2, 2);

% ADGINV(___)
% ADI = ADGINV(___)
nargoutchk(0, 1);

% Count number of variables
n = size(p, 2);



%% Algorithm

adi = zeros(6, 6, n);

Rt = permute(R, [2, 1, 3]);

adi([1,2,3],[1,2,3],:) = Rt;
adi([4,5,6],[1,2,3],:) = pagemult(-Rt, vec2skew(p));
adi([4,5,6],[4,5,6],:) = Rt;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
