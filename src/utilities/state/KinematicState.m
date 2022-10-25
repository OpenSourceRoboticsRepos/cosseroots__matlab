function o = KinematicState(pos, vel, acc, type)%#codegen
%% KINEMATICSTATE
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

% KINEMATICSTATE()
% KINEMATICSTATE(POS)
% KINEMATICSTATE(POS, VEL)
% KINEMATICSTATE(POS, VEL, ACC)
% KINEMATICSTATE(POS, VEL, ACC, TYPE)
narginchk(0, 4);

% KINEMATICSTATE(___)
% O = KINEMATICSTATE(___)
nargoutchk(0, 1);

% KINEMATICSTATE()
if nargin < 1 || isempty(pos)
  pos = zeros(0, 1);
end

% KINEMATICSTATE(POS)
if nargin < 2 || isempty(vel)
  vel = 0 .* pos;
end

% KINEMATICSTATE(POS, VEL)
if nargin < 3 || isempty(acc)
  acc = 0 .* vel;
end

% KINEMATICSTATE(POS, VEL, ACC)
if nargin < 4 || isempty(type)
  type = 'KinematicState';
end



%% Algorithm

% Ensure, state components are column vectors if they are vectors
if isrow(pos)
  pos = reshape(pos, [], 1);
end
if isrow(vel)
  vel = reshape(vel, [], 1);
end
if isrow(acc)
  acc = reshape(acc, [], 1);
end
  
% Ensure position, velocity, acceleration have the same number of columns
[np, mp] = size(pos, [ 1 , 2 ]);
[nv, mv] = size(vel, [ 1 , 2 ]);
[na, ma] = size(acc, [ 1 , 2 ]);
mc = max([ mp , mv , ma ]);

% Store data
o = cat( ...
    1 ...
  , repmat(pos, [ 1 , 1 + ( mc - mp ) ]) ...
  , repmat(vel, [ 1 , 1 + ( mc - mv ) ]) ...
  , repmat(acc, [ 1 , 1 + ( mc - ma ) ]) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
