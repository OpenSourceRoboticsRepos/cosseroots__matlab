function DT = dexpse3(wu, stol)
%% DEXPSE3
%
% Inputs:
%
%   UW                      6xN vector in se(3) composed of [ U ; W ] where U is
%                           the linear component and W the angular component.
%
% Outputs:
%
%   DT                      Description of argument DT
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% DEXPSE3(WU)
% DEXPSE3(WU, STOL)
narginchk(1, 2);

% DEXPSE3(___)
% DT = DEXPSE3(___)
nargoutchk(0, 1);

% DEXPSE3(WU)
if nargin < 2 || isempty(stol)
  stol = 1e-8;
end



%% Algorithm

nwu = size(wu, 2);

w = wu(1:3,:);
u = wu(4:6,:);

uskew = vec2skew(u);
wskew = vec2skew(w);

[~,b,c] = lieabc(w, stol);

DT = zeros(6, 6, nwu);
DT(1:3,1:3,:) = dexpso3(w, stol);
DT(4:6,1:3,:) = repmat(permute(b, [1, 3, 2]), 3, 3, 1) .* uskew + ...
              + repmat(permute(c, [1, 3, 2]), 3, 3, 1) .* ( pagemult(wskew, uskew) + pagemult(uskew, wskew) ) + ...
              + repmat(permute(dot(w, u, 1), [1,3,2]), 3, 3, 1) .* Q(w, stol);
DT(4:6,4:6,:) = DT(1:3,1:3,:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged.
