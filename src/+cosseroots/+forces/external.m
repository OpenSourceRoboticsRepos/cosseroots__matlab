function f = external(rod, t, s, g, eta, F0, F1)%#codegen
%% EXTERNAL Calculate external forces in body frame
%
% F = EXTERNAL(ROD, S, G, ETA) calculates the all external forces F acting on
% the rod expressed in the body-frame.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   S                       1xN path coordinate at which distributed forces are
%                           being evaluated.
% 
%   G                       4x4xN homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6xN vector of cross-section twists at S.
%
%   F0                      6x1 vectof of world-frame forces at proximal (S = 0)
%                           end of rod.
%
%   F1                      6x1 vectof of world-frame forces at distal (S = 1)
%                           end of rod.
%
% Outputs:
%
%   F                       6xN vector of distributed forces along path S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%       * Update H1 documentation
%       * Change name of output variable
%   2022-03-09
%       * Initial release



%% Parse arguments

% EXTERNAL(ROD, T, S, G, ETA, F0, F1)
narginchk(7, 7);

% F = EXTERNAL(___)
nargoutchk(0, 1);



%% Algorithm

% Indices of out-of-bound path coordinates
indP =   s <= 0.0;
indD = 1.0 <= s;
indI = ~( indP | indD );

% External forces are tip forces combined with distributed forces
f = [ ...
    repmat(F0, 1, sum(indP)) ...
  , feval(rod.DistributedForces, rod, t, s(indI), g(:,indI), eta(:,indI)) ...
  , repmat(F1, 1, sum(indD)) ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
