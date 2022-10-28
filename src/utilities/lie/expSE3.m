function a = expSE3(v, d, stol)%#codegen
%% EXPSE3 exponential mapping of a vector on SE3
%
% A = EXPSE3(V, D) calculates the exponential mapping of vector V onto D in SE3.
%
% A = EXPSE3(V, D, STOL) uses singularity tolerance STOL to determine if
% vector(s) V or D are singular i.e., of close-to-zero norm.
%
% Inputs:
%
%   V                       3xN array of vectors.
%
%   D                       3xN array of vectors.
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   A                       4x4xN array of exponential mappings.
%
% See also:
%   LOGSE3 LOGSO3 EXPSO3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%     * Update H1 documentation
%     * Fix call to wrong-cased function `TSO3`
%   2022-02-16
%     * Initial release



%% Parse arguments

% EXPSE3(V, D)
% EXPSE3(V, D, STOL)
narginchk(2, 3);

% EXPSE3(___)
% V = EXPSE3(___)
nargoutchk(0, 1);

% EXPSE3(A, D)
if nargin < 3
  stol = [];
end



%% Algorithm

% Count vectors
nv = size(v, 2);

% Build matrices
a = cat( ...
    1 ...
  , cat( ...
      2 ...
    , expSO3(v) ...
    , pagemult( ...
        permute( ...
            tSO3(v, stol) ...
          , [2, 1, 3] ...
        ) ...
      , permute(d, [1, 3, 2]) ...
    ) ...
  ) ...
  , cat( ...
      2 ...
    , zeros(1, 3, nv) ...
    , ones(1, 1, nv) ...
  ) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
