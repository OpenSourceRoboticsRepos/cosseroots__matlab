function h = cart2htp(R, p)%#codegen
%% CART2HTP Convert Cartesian coordinates to homogeneous transformation parameters
%
% H = CART2HTP(R, P)
%
% Inputs:
%
%   R                       3x3xN array of rotation matrices.
% 
%   P                       3xN array of translation vectors.
%
% Outputs:
%
%   H                       7xN array of homogeneous transformation parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% CART2HTP()
% CART2HTP(R)
% CART2HTP(R, P)
narginchk(0, 2);

% CART2HTP(___)
% H = CART2HTP(___)
nargoutchk(0, 1);

% CART2HTP()
if nargin < 1 || isempty(R)
  R = eye(3, 3);
end

% CART2HTP(R)
if nargin < 2 || isempty(p)
  p = zeros(3, 1);
end



%% Algorithm

% Ensure translation P is a column vector
if isvector(p)
  p = p(:);
end

% Concatenate
h = [ ...
  rotm2quat(R) ; ...
  p ; ...
];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
