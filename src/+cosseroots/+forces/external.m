function fe = external(rod, s, g, eta, F0, F1)%#codegen
%% EXTERNAL Calculate external forces in body frame
%
% FE = EXTERNAL(ROD, S, G, ETA) calculates the all external forces FE
% acting on the rod expressed in the body-frame.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   FTIP                    Tip forces at proximal (s = 0) and distal (s = 1)
%                           end given as FTIP = [ F0 , F1 ].
% 
%   S                       1xN path coordinate at which the distributed forces
%                           are being evaluated.
% 
%   G                       4x4xN homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6xN vector of cross-section twists at S.
%
% Outputs:
%
%   FE                      6xN vector of distributed forces at path coordinate
%                           S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-09
% Changelog:
%   2022-03-09
%       * Initial release



%% Parse arguments

% EXTERNAL(ROD, S, G, ETA)
narginchk(6, 6);

% FE = EXTERNAL(___)
nargoutchk(0, 1);



%% Algorithm

% Indices of out-of-bound path coordinates
indP =   s <= 0.0;
indD = 1.0 <= s;
indI = ~( indP | indD );

% External forces are tip forces combined with distributed forces
fe = [ ...
    repmat(F0, 1, sum(indP)) ...
  , feval(rod.DistributedForces, rod, s(indI), g(:,indI), eta(:,indI)) ...
  , repmat(F1, 1, sum(indD)) ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
