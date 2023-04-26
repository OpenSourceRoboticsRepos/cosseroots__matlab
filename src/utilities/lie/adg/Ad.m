function X = Ad(T)%#codegen
%% AD Calculate adjoint transformation matrix
%
% X = AD(T) calculates adjoint transformation matrix M from homogeneous
% transformation matrix T.
%
% X = AD(G) calculates adjoint transformation matrix M from homogeneous
% transformation parameters G.
%
% Inputs:
%
%   T                       4x4xNx...xK homogeneous transformation matrices as
%                             | R , P |
%                             | 0 , 1 |
%
%   G                       7xNx...xK array of homogeneous transformation
%                           parameters as
%                             [ Q ; P ]
%
% Outputs:
%
%   X                       6x6xNx...xK array of adjoint transformation matrices
%                             | R           , 0 |
%                             | skew(P) * R , R |



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Rename to `Ad` to match written formulas in math
%   2022-07-28
%     * Fix matrix display of AD in H1 documentation
%   2022-04-28
%     * Update H1 documentation providing better explanation of how the inputs
%       and outputs (must) look like
%   2022-03-18
%     * Replace deprecated `TFORM2MAT` by `TFORM2TMAT`
%   2022-03-11
%     * Simplify code by converting homogeneous transformations into their
%       homogeneous transformation matrices first, then extracting data from
%       that
%     * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%     * Update H1 documentation
%   2022-02-22
%     * Add support to also allow passing a 4x4 homogeneous transformation
%       matrix as `G` instead of only a 7x1 homogeneous transformation parameter
%   2022-02-14
%     * Replace `TFORM2CART` by `HTP2ROTM` and `HTP2TRANS`
%   2022-01-26
%     * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%   2021-12-15
%     * Change to accepting the actual transformation matrix G instead of
%       separate arguments (R, P)
%   2021-12-13
%     * Change order of arguments to match screw-theory order of notations
%   2021-11-19
%     * Update H1 documentation
%     * Rename argument `R` (position) to `P`
%     * Add support for vectorized operations
%   2021-10-07
%     * Initial release



%% Parse arguments

% AD(G)
narginchk(1, 1);

% AD(___)
% X = AD(___)
nargoutchk(0, 1);



%% Algorithm

% Convert 7xN homogeneous transformation parameters into their homogeneous
% transformation matrices
if size(T, 1) == 7
  T = tpar2tform(T);
end

% Store original size of T for later reshaping
szT = size(T, 3:max(3, ndims(T)));

% Move additional dimension into third dimension / pages
T = reshape(T, 4, 4, []);

% Count number of transformations
n = size(T, 3);

% Extract rotations and translations from homogenous transformation parameters
[R, p] = tform2cart(T);

% Initialize adjoint matrix
x = zeros(6, 6, n);

% Fill content
x(1:3,1:3,:) = R;
x(4:6,1:3,:) = pagemult(vec2skew(p), R);
x(4:6,4:6,:) = R;

% Reshape into original dimensions
X = reshape(x, [ 6 , 6 , szT ]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
