function ad = adg(R, p)%#codegen
%% ADG 
%
% AD = ADG(R, P)
%
% Inputs:
%
%   R                   3x3xN vector of rotations.
%
%   P                   3xN vector of positions.
%
% Outputs:
%
%   AD                  6x6xN array of adjoint transformations.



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

% ADG(R, P)
narginchk(2, 2);

% ADG(___)
% AD = ADG(___)
nargoutchk(0, 1);

% Count number of variables
n = size(p, 2);



%% Algorithm

ad = zeros(6, 6, n);

ad([1,2,3],[1,2,3],:) = R;
ad([4,5,6],[1,2,3],:) = pagemult(vec2skew(p), R);
ad([4,5,6],[4,5,6],:) = R;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
