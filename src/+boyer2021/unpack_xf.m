function [Q, r, n, ndot] = unpack_xf(rod, xf)%#codegen
%% UNPACK_XF 
%
% Inputs:
%
%   XF                  Description of argument XF
%
% Outputs:
%
%   Q                   Description of argument Q
%
%   R                   Description of argument R
%
%   N                   Description of argument N
%
%   NDOT                Description of argument NDOT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-21
% Changelog:
%   2021-10-21
%       * Add `narginchk` and `nargoutchk`
%   2021-10-07
%       * Initial release



%% Parse arguments

% [Q, R, N, NDOT] = UNPACK_XF(ROD, P)
narginchk(2, 2);

% [Q, R, N, NDOT] = UNPACK_XF(___)
nargoutchk(4, 4);



%% Unpack

% Quaternion
Q     = quatnormalized(xf( 0 + [1,2,3,4]));
% Position
r     = xf( 4 + [1,2,3]);
% Twist
n     = xf( 7 + [1,2,3,4,5,6]);
% Twist derivative
ndot  = xf(13 + [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
