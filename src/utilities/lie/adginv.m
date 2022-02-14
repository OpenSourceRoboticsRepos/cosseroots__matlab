function adi = adginv(g)%#codegen
%% ADGINV Calculate inverse adjoint transformation matrix
%
% ADI = ADGINV(G) calculates inverse adjoint transformation matrix ADI from
% homogeneous transformation matrix G.
%
% Inputs:
%
%   G                   4x4xN homogeneous transformation matrices.
%
% Outputs:
%
%   AD                  6x6xN array of inverse adjoint transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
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

% ADGINV(G)
narginchk(1, 1);

% ADGINV(___)
% ADI = ADGINV(___)
nargoutchk(0, 1);

% Count number of transformations
n = size(g, 2);



%% Algorithm

% Initialize adjoint matrix
adi = zeros(6, 6, n);

% Extract rotations and translations from homogenous transformation
R = htp2rotm(g);
r = htp2trans(g);

% Pre-calculate transposed rotation matrices
Rt = permute(R, [2, 1, 3]);

% Fill content
adi([1,2,3],[1,2,3],:) = Rt;
adi([4,5,6],[1,2,3],:) = pagemult(-Rt, vec2skew(r));
adi([4,5,6],[4,5,6],:) = Rt;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
