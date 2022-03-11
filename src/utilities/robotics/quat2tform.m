function g = quat2tform(q)%#codegen
%% QUAT2TFORM
%
% G = QUAT2TFORM(Q)
%
% Inputs:
%
%   Q                       4xN array of quaternions.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% QUAT2TFORM(Q)
narginchk(1, 1);

% QUAT2TFORM(___)
% G = QUAT2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure Q is a column vector
q = reshape(q, 4, []);

% Dispatch
g = tform(q, zeros(3, size(q, 2)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
