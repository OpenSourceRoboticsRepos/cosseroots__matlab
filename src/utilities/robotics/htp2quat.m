function q = htp2quat(h)%#codegen
%% HTP2QUAT Extract quaternion from homogeneous transformation parameters
%
% Q = HTP2QUAT(H) extracts quaternion Q from homogeneous transformation matrix
% parameters H.
%
% Inputs:
%
%   H                       7xN array of homogeneous transformation matrices
%                           parameters composed of [ Q , P ], quaternions Q and
%                           translation P.
%
% Outputs:
%
%   Q                       4xN array of quaternions.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP2QUAT(H)
narginchk(1, 1);

% HTP2QUAT(___)
% Q = HTP2QUAT(___)
nargoutchk(0, 1);



%% Algorithm

% Simply extract the first four rows from the homogeneous transformation
% matrices' parametrization.
q = h([1,2,3,4],:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
