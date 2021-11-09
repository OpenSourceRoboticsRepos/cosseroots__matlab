function [Q, r, n, ndot, L, Qa] = unpack_xb(xb)%#codegen
%% UNPACK_XB 
%
% Inputs:
%
%   XB                  Description of argument XB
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
%
%   L                   Description of argument L
%
%   QA                  Description of argument QA



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-21
% Changelog:
%   2021-10-21
%       * Add `narginchk` and `nargoutchk`
%   2021-10-07
%       * Initial release



%% Parse arguments

% [Q, R, N, NDOT, LAMBDA, QA] = UNPACK_XB(P)
narginchk(1, 1);

% [Q, R, N, NDOT, LAMBDA, QA] = UNPACK_XB(P)
nargoutchk(6, 6);



%% Unpack

% Total number of states
numx = numel(xb);
% Number of state coordinates
num_xf = 4 + 3 + 6 + 6;
% Number of generalized coordinates
numq = (numx - (num_xf + 6)) / 3;

% Unpack what's in common with the forward state
[Q, r, n, ndot] = boyer2021.unpack_xf(xb);

% Internal wrenches of cross section
L  = xb(num_xf +     (1:6));
% Generalized internal forces of cross section
Qa = xb(num_xf + 6 + (1:numq));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
