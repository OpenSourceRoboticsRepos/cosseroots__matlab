function [Fext, vFext] = tangentExternalForce(obj, wrench, T, vzeta)%#codegen
%% TANGENTEXTERNALFORCE Calculate tangent of external force on body.
%
% [FEXT, VFEXT] = TANGENTEXTERNALFORCE(OBJ, WRENCH, T, VZETA) calculates tangent
% of external force VFEXT for wrench WRENCH applied to rigid body OBJ at
% position coordinates T with variation VZETA.
%
% Inputs:
%
%   OBJ                     Rigid body object.
% 
%   WRENCH                  6xN array of external wrenches on body expressed in
%                           body frame.
% 
%   T                       4x4xN array of body configuration.
% 
%   VZETA                   4xVxN array of variation of body configuration.
%
% Outputs:
%
%   FEXT                    6xN array of external forces expressed in body
%                           coordinates.
%
%   FEXT                    6xVxN array of variation of external forces
%                           expressed in base frame.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% TANGENTEXTERNALFORCE(OBJ, WRENCH, T, VZETA)
narginchk(4, 4);

% [FEXT, VFEXT] = TANGENTEXTERNALFORCE(___)
nargoutchk(2, 2);



%% Algorithm

% Fext = Ad(T)^T * W
Fext_ = pagemult( ...
    permute( ...
        Ad(T) ...
      , [2, 1, 3] ...
    ) ...
  , permute(wrench, [1, 3, 2]) ...
);
Fext = permute(Fext_, [1, 3, 2]);

% vFext = ( Ad(T) * ad(zeta) ) ^ T * w
%       = ad(zeta)^T * Ad(T)^T * w
%       = ad(zeta)^T * Fext
vFext = permute(pagemult(permute(ad(vzeta), [2, 1, 3]), Fext_), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
