function ad = adg(g)%#codegen
%% ADG Calculate adjoint transformation matrix
%
% AD = ADG(G) calculates adjoint transformation matrix AD from homogeneous
% transformation matrix G.
%
% Inputs:
%
%   G                       4x4xN homogeneous transformation matrices or 7xN
%                           array of homogeneous transformation parameters
%
% Outputs:
%
%   AD                      6x6xN array of adjoint transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Add support to also allow passing a 4x4 homogeneous transformation
%       matrix as `G` instead of only a 7x1 homogeneous transformation parameter
%   2022-02-14
%       * Replace `TFORM2CART` by `HTP2ROTM` and `HTP2TRANS`
%   2022-01-26
%       * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%   2021-12-15
%       * Change to accepting the actual transformation matrix G instead of
%       separate arguments (R, P)
%   2021-12-13
%       * Change order of arguments to match screw-theory order of notations
%   2021-11-19
%       * Update H1 documentation
%       * Rename argument `R` (position) to `P`
%       * Add support for vectorized operations
%   2021-10-07
%       * Initial release



%% Parse arguments

% ADG(G)
narginchk(1, 1);

% ADG(___)
% AD = ADG(___)
nargoutchk(0, 1);



%% Algorithm

% Given a conventional homogeneous transformation
if size(g, 1) == 4
  % Extract rotations and translations from homogeneous transformation matrix
  R = g([1,2,3],[1,2,3],:);
  r = permute(g([1,2,3],4,:), [1, 3, 2]);
  
% Given a homogeneous transformation parametrization 
else
  % Extract rotations and translations from homogenous transformation parameters
  R = htp2rotm(g);
  r = htp2trans(g);
  
end

% Count number of transformations
n = size(R, 3);

% Initialize adjoint matrix
ad = zeros(6, 6, n);

% Fill content
ad([1,2,3],[1,2,3],:) = R;
ad([4,5,6],[1,2,3],:) = pagemult(vec2skew(r), R);
ad([4,5,6],[4,5,6],:) = R;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
