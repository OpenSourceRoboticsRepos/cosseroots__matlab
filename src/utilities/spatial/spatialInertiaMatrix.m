function sim = spatialInertiaMatrix(mass, inertia, com)%#codegen
%% SPATIALINERTIAMATRIX Generate a spatial inertia matrix
%
% SIM = SPATIALINERTIAMATRIX(MASS, INERTIA) creates spatial inertia matrix SIM
% from linear mass MASS and spatial moment of inertia tensor INERTIA.
%
% SIM = SPATIALINERTIAMATRIX(MASS, INERTIA, COM) takes into account the center
% of mass offset COM when calculating SIM.
%
% Inputs:
%
%   M                       Scalar mass of body.
% 
%   J                       3x3 moment of inertia tensor.
% 
%   COM                     3x1 vector of center of mass of body for which to
%                           calculate the spatial inertia matrix.
%
% Outputs:
%
%   SIM                     6x6 spatial inertia matrix with respect to point P
%                           located at COM from center of mass.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Parse arguments

% SPATIALINERTIAMATRIX(MASS, INERTIA)
% SPATIALINERTIAMATRIX(MASS, INERTIA, COM)
narginchk(2, 3);

% SIM = SPATIALINERTIAMATRIX(___)
nargoutchk(0, 1);

% SPATIALINERTIAMATRIX(MASS, INERTIA)
if nargin < 3 || isempty(com)
  com = zeros(3, 1)
end



%% Algorithm

% Pre-calculate skew-symmetric matrix of center of mass
scom = vec2skew(com);

% Build spatial inertia matrix
sim = [ ...
  inertia                 , mass .* scom      ; ...
  mass .* transpose(scom) , mass .* eye(3, 3) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
