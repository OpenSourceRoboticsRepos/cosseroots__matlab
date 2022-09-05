function x = model(v)
%% MODEl
%
% X = MODEL()
%
% X = MODEL(V)
%
% Inputs:
%
%   V                       Vx1 array of variations of a system's states.
%
% Outputs:
%
%   X                       Structure with fields
%                             V       Vx1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-08
% Changelog:
%   2022-08-08
%       * Initial release



%% Parse arguments

% MODEL()
% MODEL(V)
narginchk(0, 1);

% MODEL(___)
% X = MODEL(___)
nargoutchk(0, 1);

% MODEL()
if nargin < 1
  v     = zeros(0, 1);
end



%% Algorithm

% Build structure
% x = struct( ...
%     'type_' , 'robotics.state.variation.model' ...
%   , 'v'    , v ...
% );
x = cat(1, v);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
