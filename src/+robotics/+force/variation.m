function vF = variation(F, vzeta)
%% VARIATION Variation of a force
%
% VF = VARIATION(F, VZETA)
%
% Inputs:
% 
%   F                       6xN force vector in body coordinates.
%
%   VZETA                   6xN variation of homogeneous variations.
%
% Outputs:
%
%   VF                      6xN variation of force F.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-19
% Changelog:
%   2022-09-19
%       * Change order of arguments to be in line with `FORCE2LOCAL`
%       * Enforce F and VETA have the same number of columns if both are
%       matrices
%   2022-08-05
%       * Change code to complete the variation of a force without assuming
%       anything about how VZETA looks like
%   2022-05-02
%       * Initial release



%% Parse arguments

% VARIATION(F, VZETA)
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
      , permute(F, [1, 3, 2]) ...
    ) ...
  , [1, 3, 2] ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
