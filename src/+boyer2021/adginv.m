function adi = adginv(R, p)%#codegen
%% ADGINV 
%
% ADI = ADGINV(R, P)
%
% Inputs:
%
%   R                   3x3xN vector of rotations.
%
%   P                   3xN vector of positions.
%
% Outputs:
%
%   AD                  6x6xN array of inverse adjoint transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-13
% Changelog:
%   2021-12-13
%       * Change order of arguments to match screw-theory order of notations
%   2021-11-19
%       * Update H1 documentation
%       * Rename argument `R` (position) to `P`
%       * Add support for vectorized operations
%   2021-10-07
%       * Initial release



%% Parse arguments

% ADGINV(R, P)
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
