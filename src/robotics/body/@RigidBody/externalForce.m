function Fext = externalForce(obj, wrench, T)%#codegen
%% EXTERNALFORCE Calculate external force in local coordinates
%
% FEXT = EXTERNALFORCE(OBJ, WRENCH, T) calculates external force FEXT expressed
% in base coordinates from external force FEXT given in body frame and rigid
% body homogeneous transformation matrix T.
%
% Inputs:
%
%   OBJ                     Rigid body object.
% 
%   WRENCH                  6xN array of external wrenches on body expressed in
%                           body frame.
% 
%   T                       4x4xN array of homogeneous transformation matrices
%                           of rigid body's coordinates.
%
% Outputs:
%
%   FEXT                    6xN array of forces expressed in base frame.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% FEXT = EXTERNALFORCE(OBJ, FEXT, T)
narginchk(3, 3);

% EXTERNALFORCE(___)
% FEXT = EXTERNALFORCE(___)
nargoutchk(0, 1);



%% Algorithm

% Fext = Ad(T)^T * W
Fext = permute( ...
    pagemult( ...
        permute( ...
            Ad(T) ...
          , [2, 1, 3] ...
        ) ...
      , permute(wrench, [1, 3, 2]) ...
    ) ...
  , [1, 3, 2] ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
