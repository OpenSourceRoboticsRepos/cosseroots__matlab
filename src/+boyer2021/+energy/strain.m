function e = strain(rod, y, varargin)
%% STRAIN
%
% STRAIN(ROD, Y)
%
% STRAIN(ROD, Y, MODE)
%
% STRAIN(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Y                   Rod state as [ Q0 , R0 , Q , ETA0 , DQ ]
%
%   MODE                Description of argument MODE
%
% Outputs:
%
%   ES                  Description of argument ES



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Initial release



%% Parse arguments

narginchk(2, Inf);

nargoutchk(0, 1);



%% Algorithm

e = boyer2021.energy.linear_strain(rod, y, varargin{:}) + ...
    + boyer2021.energy.angular_strain(rod, y, varargin{:});


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
