function o = ForceState(inrtl, acttn, type)%#codegen
%% FORCESTATE
%
% Outputs:
%
%   O                       Description of argument O



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-20
% Changelog:
%   2022-09-20
%       * Initial release



%% Parse arguments

% FORCESTATE()
% FORCESTATE(INERTIAL)
% FORCESTATE(INERTIAL, ACTUATION)
% FORCESTATE(INERTIAL, ACTUATION, TYPE)
narginchk(0, 3);

% FORCESTATE(___)
% O = FORCESTATE(___)
nargoutchk(0, 1);

% FORCESTATE()
if nargin < 1 || isempty(inrtl)
  inrtl = zeros(0, 1);
end

% FORCESTATE(INERTIAL)
if nargin < 2 || isempty(acttn)
  acttn = zeros(0, size(inrtl, 2));
end

% FORCESTATE(INERTIAL, ACTUATION)
if nargin < 3 || isempty(type)
  type = 'ForceState';
end



%% Algorithm

% Ensure, state components are column vectors if they are vectors
if isrow(inrtl)
  inrtl = reshape(inrtl, [], 1);
end
if isrow(acttn)
  acttn = reshape(acttn, [], 1);
end
  
% Ensure position, velocity, acceleration have the same number of columns
[np, mp] = size(inrtl, [ 1 , 2 ]);
[nv, mv] = size(acttn, [ 1 , 2 ]);
mc = max([ mp , mv ]);

% Store data
o = cat( ...
    1 ...
  , repmat(inrtl, [ 1 , 1 + ( mc - mp ) ]) ...
  , repmat(acttn , [ 1 , 1 + ( mc - mv ) ]) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
