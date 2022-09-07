function xi = vd2xi(vd)%#codegen
%% VD2XI Extract variation of strain positions from variation of elastic deformation state vector
%
% XI = VD2XI(VD) extracts variation of strain positions XI from variation of
% elastic deformation state D.
%
% Inputs:
%
%   VD                      12xVxN or 18xvXN array of variations of elastic
%                           deformations.
%
% Outputs:
%
%   XI                      6xVxN array of strain positions.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VD2XI(VD)
narginchk(1, 1);

% VD2XI(___)
% XI = VD2XI(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xi = hslice(vd, 1, [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
