function x = model(u, udot, uddot)
%% MODEL
%
% X = MODEL()
%
% X = MODEL(U)
%
% X = MODEL(U, UDOT)
%
% X = MODEL(U, UDOT, UDDOT)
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
% Date: 2022-08-08
% Changelog:
%   2022-08-08
%       * Initial release



%% Parse arguments

% MODEL()
% MODEL(U)
% MODEL(U, UDOT)
% MODEL(U, UDOT, UDDOT)
narginchk(0, 3);

% MODEL(___)
% X = MODEL(___)
nargoutchk(0, 1);

% MODEL()
if nargin < 1
  u     = zeros(0, 1);
  udot  = zeros(0, 1);
  uddot = zeros(0, 1);
end

% Ensure U is a column vector
if isvector(u) && ~isempty(u)
  u = u(:);
end

% MODEL(U)
if nargin < 2 || isempty(udot)
  udot = 0 .* u;
end

% MODEL(U, UDOT)
if nargin < 3 || isempty(uddot)
  uddot = 0 .* u;
end



%% Algorithm

% Build structure
% x = struct( ...
%     'type_' , 'robotics.state.model' ...
%   , 'u'    , u ...
%   , 'udot' , udot ...
%   , 'uddot', uddot ...
% );
x = cat(1, u, udot, uddot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
