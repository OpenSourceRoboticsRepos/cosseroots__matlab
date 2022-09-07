function xiddot = d2xiddot(d)%#codegen
%% D2XIDDOT Extract strain accelerations from elastic deformation state vector
%
% XIDDOT = D2XIDDOT(D) extracts strain accelerations XIDDOT from elastic
% deformations state D.
%
% Inputs:
%
%   D                       18xN array of elastic deformations.
%
% Outputs:
%
%   XIDDOT                  6xN array of strain accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% D2XIDDOT(D)
narginchk(1, 1);

% D2XIDDOT(___)
% XI = D2XIDDOT(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xiddot = hslice(d, 1, [13,14,15,16,17,18]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
