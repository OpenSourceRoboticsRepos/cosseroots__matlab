function xi = d2xi(d)%#codegen
%% D2XI Extract strain positions from elastic deformation state vector
%
% XI = D2XI(D) extracts strain positions XI from elastic deformation state D.
%
% Inputs:
%
%   D                       12xN or 18xN array of elastic deformations.
%
% Outputs:
%
%   XI                      6xN array of strain positions.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% D2XI(D)
narginchk(1, 1);

% D2XI(___)
% XI = D2XI(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
xi = hslice(d, 1, [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
