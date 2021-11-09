function [Q, r, n, ndot, L, Qa] = unpack_xb(rod, xb)%#codegen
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

% [Q, R, N, NDOT, LAMBDA, QA] = UNPACK_XB(ROD, P)
narginchk(2, 2);

% [Q, R, N, NDOT, LAMBDA, QA] = UNPACK_XB(___)
nargoutchk(6, 6);



%% Unpack

% Total number of states
nx = numel(xb);
% Number of state coordinates
nxf = 4 + 3 + 6 + 6;
% Number of generalized coordinates
nq = (nx - (nxf + 6)) / 3;

% Unpack what's in common with the forward state
[Q, r, n, ndot] = boyer2021.unpack_xf(rod, xb);

% Internal wrenches of cross section
L  = xb(nxf +     (1:6));
% Generalized internal forces of cross section
Qa = xb(nxf + 6 + (1:nq));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
