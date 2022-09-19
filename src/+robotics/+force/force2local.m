function F = force2local(f, g)%#codegen
%% FORCE2LOCAL Transform a global force to local coordinates
%
% FL = FORCE2LOCAL(FG, G) transforms global force FG to local force FL given the
% homogeneous transformation G from global to local coordinates.
%
% Inputs:
%
%   F                       6xN array of global forces.
% 
%   G                       RigidBodyState of N samples.
%
% Outputs:
%
%   F                       6xN array of local forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-19
% Changelog:
%   2022-09-19
%       * Initial release



%% Parse arguments

% FORCE2LOCAL(F, G)
narginchk(2, 2);

% FORCE2LOCAL(___)
% F = FORCE2LOCAL(___)
nargoutchk(0, 1);



%% Algorithm

% F = Ad(g)^T * f
F = permute( ...
    pagemult( ...
        permute( ...
            adg(g) ...
          , [2, 1, 3] ...
        ) ...
      , permute( ...
          f ...
        , [1, 3, 2]) ...
      ) ...
    , [1, 3, 2] ...
  );



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
