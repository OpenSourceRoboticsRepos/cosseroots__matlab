function a = expSE3(v, d, stol)%#codegen
%% EXPSE3
%
% A = EXPSE3(V)
%
% A = EXPSE3(V, D)
%
% Inputs:
%
%   V                       Description of argument V
%
% Outputs:
%
%   A                       Description of argument A



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-16
% Changelog:
%   2022-02-16
%       * Initial release



%% Parse arguments

% EXPSE3(A, D)
% EXPSE3(A, D, STOL)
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
            tso3(v, stol) ...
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

% a = [ ...
%   expSO3(v) , pagemult(permute(tso3(v, stol), [2, 1, 3]), permute(d, [1, 3, 2]), [1, 3, 2]) ; ...
%   0.0 , 0.0 , 0.0 , 1.0 ; ...
% ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
