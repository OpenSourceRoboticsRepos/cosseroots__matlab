function v = logSE3(R, p, stol)%#codegen
%% LOGSE3
%
% Inputs:
%
%   R                       Description of argument R
%
%   P                       Description of argument P
%
%   STOL                    Description of argument STOL
%
% Outputs:
%
%   V                       Description of argument V



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%       * Initial release



%% Parse arguments

% LOGSE3(R, P)
% LOGSE3(R, P, STOL)
narginchk(2, 3);

% LOGSE3(___)
% V = LOGSE3(___)
nargoutchk(0, 1);

% LOGSE3(R, P)
if nargin < 3
  stol = [];
end



%% Algorithm

t = logSO3(R, stol);

v = [ t ; permute(pagemult(permute(tSO3(t), [2, 1, 3]), permute(p, [1, 3, 2])), [1, 3, 2]) ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
