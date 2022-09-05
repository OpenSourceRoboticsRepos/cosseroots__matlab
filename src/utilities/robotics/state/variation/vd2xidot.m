function xidot = vd2xidot(vd)%#codegen
%% VD2XIDOT Extract variation of strain velocities from variation of elastic deformation state vector
%
% XIDOT = VD2XIDOT(VD) extracts strain velocities XIDOT from elastic deformation
% state D.
%
% Inputs:
%
%   VD                      18xvXN array of variations of elastic deformations.
%
% Outputs:
%
%   XIDOT                   6xVxN array of strain velocitites.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VD2XIDOT(VD)
narginchk(1, 1);

% VD2XIDOT(___)
% XI = VD2XIDOT(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xidot = hslice(vd, 1, [7,8,9,10,11,12]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
