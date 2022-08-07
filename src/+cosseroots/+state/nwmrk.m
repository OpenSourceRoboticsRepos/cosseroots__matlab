function x = nwmrk(u, udot, uddot)
%% NWMRK
%
% X = NWMRK()
%
% X = NWMRK(U)
%
% X = NWMRK(U, UDOT)
%
% X = NWMRK(U, UDOT, UDDOT)
%
% Inputs:
%
%   U                       GxN array of Gx1 position values over N samples.
%
%   UDOT                    VxN array of Vx1 velocity values over N samples.
%
%   UDDOT                   VxN array of Vx1 acceleration over N samples.
%
% Outputs:
%
%   X                       Structure with fields
%                             U       GxN
%                             UDOT    VxN
%                             UDDOT   VxN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-07
% Changelog:
%   2022-08-07
%       * Initial release



%% Parse arguments

% NWMRK()
% NWMRK(U)
% NWMRK(U, UDOT)
% NWMRK(U, UDOT, UDDOT)
narginchk(0, 3);

% NWMRK(___)
% X = NWMRK(___)
nargoutchk(0, 1);

% NWMRK()
if nargin < 1
  u     = zeros(0, 1);
  udot  = zeros(0, 1);
  uddot = zeros(0, 1);
end

% Ensure U is a column vector
if isvector(u) && ~isempty(u)
  u = u(:);
end

% NWMRK(U)
if nargin < 2 || isempty(udot)
  udot = 0 .* u;
end

% NWMRK(U, UDOT)
if nargin < 3 || isempty(uddot)
  uddot = 0 .* u;
end



%% Algorithm

% Build structure
x = struct( ...
    'type_' , 'cosseroots.state.nwmrk' ...
  , 'u'    , u ...
  , 'udot' , udot ...
  , 'uddot', uddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
