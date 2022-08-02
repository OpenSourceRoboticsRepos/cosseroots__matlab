function vf = distributed(rod, t, s, g, eta, vpsi, veta)%#codegen
%% DISTRIBUTED Calculate variation of distributed forces along the rod
%
% FE = DISTRIBUTED(ROD, T, S, G, ETA) evaluates the variation of distributed
% forces on the rod at path coordinate S with homogeneous transformation G and
% twist vector ETA.
%
% This function makes use of the ROD object's property `FBar` to evaluate the
% respective distributed in between at 0 < s < 1 (FBar).
% `FBar` must be callbacks of (ROD, S, G, ETA) e.g.,
%   FBar = @(ROD, S, G, ETA) ROD.Rho * ROD.A * ROD.Gravity;
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate distributed forces.
% 
%   S                       Path coordinate at which the distributed forces are
%                           being evaluated.
% 
%   G                       4x4 homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6x1 vector of cross-section twists at S.
%
%   VPSI                    6xN vector of variation of G.
%
%   VETA                    6xN array of variations of ETA.
%
% Outputs:
%
%   VF                      6x1 vector of variation distributed forces at path
%                           coordinate S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release



%% Parse arguments

% DISTRIBUTED(ROD, T, S, G, ETA, VPSI, VETA)
narginchk(7, 7);

% F = DISTRIBUTED(___)
nargoutchk(0, 1);



%% Algorithm

% Distributed forces along path
fd = cosseroots.forces.distributed(rod, t, s, g, eta);
Qd = tform2quat(g);

% Adjoint transformation to transfrom distributed world forces into external
% body force
gd = adg(quat2tform(Qd));

% Build a 6x6 matrix to transform wrenches
vgd = ady(vpsi .* [ 1 ; 1 ; 1 ; 0 ; 0 ; 0 ]);

% And transform the wrench with the incremental angular twist
vf = permute(pagemult(permute(vgd, [2, 1, 3]), pagemult(permute(gd, [2, 1, 3]), permute(fd, [1, 3, 2]))), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
