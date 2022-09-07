function xiddot = vd2xiddot(vd)%#codegen
%% VD2XIDDOT Extract variation of strain accelerations from variation of elastic deformation state vector
%
% XIDDOT = VD2XIDDOT(VD) extracts variation strain accelerations XIDDOT from
% variation of elastic deformations state VD.
%
% Inputs:
%
%   VD                      12xVxN or 18xvXN array of variations of elastic
%                           deformations.
%
% Outputs:
%
%   XIDDOT                  6xVxN array of strain accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VD2XIDDOT(VD)
narginchk(1, 1);

% VD2XIDDOT(___)
% XI = VD2XIDDOT(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xiddot = hslice(vd, 1, [13,14,15,16,17,18]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
