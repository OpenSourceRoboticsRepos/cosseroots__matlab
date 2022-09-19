function fb = transform(fa, g)%#codegen
%% TRANSFORM Transform a force from one coordinate system to another
%
% FB = TRANSFORM(FA, GAB) transforms force FA to force FB given the homogeneous
% transformation GAB from system A to system B.
%
% Inputs:
%
%   FA                      6xN array of forces expressed in system A.
% 
%   GAB                     7xN array of kinematic transformations from system A
%                           to system B.
%
% Outputs:
%
%   FB                      6xN array of forces expressed in system B.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-19
% Changelog:
%   2022-09-19
%       * Initial release



%% Parse arguments

% TRANSFORM(FA, GAB)
narginchk(2, 2);

% TRANSFORM(___)
% FB = TRANSFORM(___)
nargoutchk(0, 1);



%% Algorithm

% F = Ad(g)^T * f
fb = permute( ...
    pagemult( ...
        permute( ...
            adg(g) ...
          , [2, 1, 3] ...
        ) ...
      , permute( ...
          fa ...
        , [1, 3, 2]) ...
      ) ...
    , [1, 3, 2] ...
  );



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
