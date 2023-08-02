function wu = logSE3(T, stol)
%% LOGSE3
%
% WU = LOGSE3(T)
%
% Inputs:
%
% Outputs:
%
%   T                       4x4xN array of transformation matrices in SE(3).
%
% Outputs:
%
%   WU                      6xN vector in se(3) composed of [ W ; U ] where W is
%                           the angular component and U is the linear component.
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% LOGSE3(T)
% LOGSE3(T, STOL)
narginchk(1, 2);

% LOGSE3(___)
% WU = LOGSE3(___)
nargoutchk(0, 1);

% LOGSE3(T)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

R = T(1:3,1:3,:);
t = T(1:3,4,:);

w = logSO3(R, stol);

wu = cat(1, w, permute(pagemult(Vinv(w, stol), t), [1, 3, 2]));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
