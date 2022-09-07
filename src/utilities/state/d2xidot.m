function xidot = d2xidot(d)%#codegen
%% D2XIDOT Extract strain velocities from elastic deformation state vector
%
% XIDOT = D2XIDOT(D) extracts strain velocities XIDOT from elastic deformation
% state D.
%
% Inputs:
%
%   D                       12xN or 18xN array of elastic deformations.
%
% Outputs:
%
%   XIDOT                   6xN array of strain velocitites.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% D2XIDOT(D)
narginchk(1, 1);

% D2XIDOT(___)
% XI = D2XIDOT(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xidot = hslice(d, 1, [7,8,9,10,11,12]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
