function q = tpar2quat(g)%#codegen
%% TPAR2QUAT
%
% Q = TPAR2QUAT(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations parameters.
%
% Outputs:
%
%   Q                       4xN array of quaternions.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TPAR2QUAT` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-09-06
%       * Remove persistent indices array in favor of faster inline colon
%       operator
%   2022-08-05
%       * Use `HSLICE` in order to preserve array dimensionality
%   2022-03-11
%       * Initial release



%% Parse arguments

% TPAR2QUAT(G)
narginchk(1, 1);

% TPAR2QUAT(___)
% Q = TPAR2QUAT(___)
nargoutchk(0, 1);



%% Algorithm

% Just extract quaternions
q = hslice(g, 1, 1:4);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
