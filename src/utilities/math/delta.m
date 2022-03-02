function d = delta(idx, dim)%#codegen
%% DELTA Create N-dim zero vector with a single 1 (one).
%
% D = DELTA(IDX, DIM) creates a DIM-dimensional vector D where the IDX-th entry
% is 1.
%
% Inputs:
%
%   IDX                     Kx1 vector of (row)-indices that should be 1.
%
%   DIM                     Scalar value defining the dimension of the returning
%                           vector/array D.
%
% Outputs:
%
%   D                       NxK arary with 1s in the IDX'th row(s).



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2021-11-30
%       * Add H1 documentation
%       * Add `NARGINCHK` and `NARGOUTCHK`
%       * Add support for IDX being an Nx1 vector
%   2021-10-07
%       * Initial release



%% Parse arguments

% DELTA(IDX, DIM)
narginchk(2, 2);

% DELTA(___)
nargoutchk(0, 1);



%% Algorithm

d = eye(dim, dim);
d = d(:,idx);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
