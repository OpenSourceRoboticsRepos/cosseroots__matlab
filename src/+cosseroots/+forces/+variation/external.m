function vf = external(rod, t, s, g, eta, vpsi, veta, F0, F1)%#codegen
%% EXTERNAL Calculate variation of external forces in body frame
%
% F = EXTERNAL(ROD, S, G, ETA) calculates the variation of external forces F
% acting on the rod expressed in the body-frame.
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
%   ETA                     6xN array  of cross-section twists at S.
%
%   VPSI                    6xN vector of variation of G.
%
%   VETA                    6xN array of variations of ETA.
%
%   F0                      6x1 vectof of world-frame forces at proximal (S = 0)
%                           end of rod.
%
%   F1                      6x1 vectof of world-frame forces at distal (S = 1)
%                           end of rod.
%
% Outputs:
%
%   VF                      6xN vector of variation of distributed forces along
%                           path S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release



%% Parse arguments

% EXTERNAL(ROD, T, S, G, ETA, VPSI, VETA F0, F1)
narginchk(9, 9);

% F = EXTERNAL(___)
nargoutchk(0, 1);



%% Algorithm

% External forces along path
fe = cosseroots.forces.external(rod, t, s, g, eta, zeros(6, numel(s)), repmat(F1, 1, numel(s)));

% Adjoint transformation to transfrom external world force into external body
% force
ge = adg(g);

% Build a 6x6 matrix to transform wrenches
vgd = ady(vpsi .* [ 1 ; 1 ; 1 ; 0 ; 0 ; 0 ]);

% And transform the wrench with the incrementam angular twist
vf = permute(pagemult(permute(vgd, [2, 1, 3]), pagemult(permute(ge, [2, 1, 3]), permute(fe, [1, 3, 2]))), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
