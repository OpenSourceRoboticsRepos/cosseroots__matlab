function f = external(rod, s, g, eta)%#codegen
%% EXTERNAL Calculate external forces on the rod
%
% FE = EXTERNAL(ROD, S, G, ETA) evaluates the external forces on the rod at path
% coordinate S with homogeneous transformation G and twist vector ETA.
%
% This function makes use of the ROD object's properties `F0`, `F1`, and `FBar`
% to evaluate the respective external force at s == 0 (F0), s == 1 (F1), and in
% between at 0 < s < 1 (FBar).
%
% These properties must be callbacks of (ROD, S, G, ETA) e.g.,
%   FBar = @(ROD, S, G, ETA) adinv(g) * ROD.Rho * ROD.A * ROD.Gravity;
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   S                       Path coordinate at which the external forces are
%                           being evaluated.
% 
%   G                       4x4 homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6x1 vector of cross-section twists at S.
%
% Outputs:
%
%   FE                      6x1 vector of external forces at path coordinate S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-21
% Changelog:
%   2022-01-21
%       * Code cleanup
%   2021-12-15
%       * Initial release



%% Parse arguments

% EXTERNAL(ROD, S, G)
% EXTERNAL(ROD, S, G, ETA)
narginchk(3, 4);

% FE = EXTERNAL(___)
nargoutchk(0, 1);

% EXTERNAL(ROD, S, G)
if nargin < 4 || isempty(eta)
  eta = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end



%% Algorithm

% Proximal force
if s <= 0
  f = feval(rod.F0, rod, s, g, eta);
  
% Distal force
elseif s >= 1
  f = feval(rod.F1, rod, s, g, eta);
  
% Distributed force
else
  f = feval(rod.FBar, rod, s, g, eta);
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
