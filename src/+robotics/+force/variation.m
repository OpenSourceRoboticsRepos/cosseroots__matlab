function vF = variation(vzeta, F)
%% VARIATION Variation of a force
%
% VF = VARIATION(VZETA, F)
%
% Inputs:
%
%   VZETA                   6xV variation of homogeneous variations.
% 
%   F                       6xN force vector in body coordinates.
%
% Outputs:
%
%   VF                      6xVxN variation of force F.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Change code to complete the variation of a force without assuming
%       anything about how VZETA looks like
%   2022-05-02
%       * Initial release



%% Parse arguments

% VARIATION(VZETA, F)
narginchk(2, 2);

% VARIATION(___)
% VF = FORCE(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate variation of force
vF = permute( ...
    pagemult( ...
        permute( ...
            ady( ...
                vzeta ...
              ) ...
          , [2, 1, 3] ...
        ) ...
      , F ...
    ) ...
  , [1, 3, 2] ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
