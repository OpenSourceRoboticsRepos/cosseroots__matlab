function hp = draw(mdl, q, varargin)
%% DRAW Plot a model given a kinematic state
%
% DRAW(MODEL, Q) plots the kinematic tree model MODEL given its configuration
% state Q.
%
% DRAW(MODEL, T, Q) plots the kinematic tree at time T.
%
% HP = DRAW(___) returns handles to the plot objects.
%
% Inputs:
%
%   MODEL                   Kinematic tree object.
%
%   T                       Scalar time value.
% 
%   Q                       1xJ joint structure of kinematic tree with fields
%                             q       Px1
%                             qdot    Vx1
%                             qddot   Vx1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-31
% Changelog:
%   2022-08-31
%       * Add support to omit argument `T`
%   2022-08-29
%       * Rename to `DRAW`
%   2022-08-24
%       * Initial release



%% Parse arguments

% DRAW(MODEL, Q)
% DRAW(MODEL, Q, Name, Value, ...)
% DRAW(MODEL, T, Q)
% DRAW(MODEL, T, Q, Name, Value, ...)
narginchk(2, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(mdl, q, varargin{:});

% DRAW(AX, MODEL, Q)
% DRAW(AX, MODEL, T, Q)
% DRAW(AX, MODEL, Q, Name, Value, ...)
% DRAW(AX, MODEL, T, Q, Name, Value, ...)
if ~isempty(ax)
  narginchk(3, Inf);
  
end

% DRAW(___)
% HP = DRAW(___)
nargoutchk(0, 1);

% Pop required arguments off of the list of arguments
mdl = args{1};
args(1) = [];
% DRAW(MODEL, Q)
if nargs == 2
  args = [ {0.0} , args ];
  
% DRAW(MODEL, Q, Name, Value)
% DRAW(MODEL, T, Q)
% DRAW(MODEL, T, Q, Name, Value)
else
  % DRAW(MODEL, Q, Name, Value)
  if ~isnumeric(args{2}) && ischar(args{2})
    args = [ {0.0} , args ];
  end
end
t   = args{1};
q   = args{2};
args([1,2]) = [];

% % Parse variable argument list
% kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Algorithm

% Counter of ...
nj = mdl.NJoints;

% Reconstruct states of each body
x = robotics.kinematics.forward(mdl, t, q);

% A zero state
g0 = tformunit();

% World state
xw = mdl.World.X0;

% Main group is for the model
hm = hggroup( ...
    'Tag', 'Model' ...
  , 'Parent', ax ...
);
hb = hggroup( ...
    'Tag', 'Bodies' ...
  , 'Parent', hm ...
);
hj = hggroup( ...
    'Tag', 'Joints' ...
  , 'Parent', hm ...
);

% Create transformation objects for each body
hjt = arrayfun(@(ij) hgtransform('Tag', sprintf('Joint%d', ij)), 1:nj);
hbt = arrayfun(@(ij) hgtransform('Tag', sprintf('Body%d', ij)), 1:nj);

% Set parent of the transformation objects to the respective groups
set(hjt, 'Parent', hj);
set(hbt, 'Parent', hb);

% Loop over each body and plot it
for ij = 1:nj
  % Joint tree configuration
  jt = mdl.Tree(ij);
  
  % Body object, its parent index, and the joint object
  b_ = mdl.Body{ij};
  p = jt.Parent;
  j_ = mdl.Joint{ij};
  
  % Parent is world
  if p == 0
    xp = xw;
  
  % Parent is another body
  else
    xp = x(p);
  
  end
  
  %%% First, handle the joint
  % Draw joint
  hj_ = draw(ax, j_, t, g0, q(ij).q);
  % Set parent of joint drawing to its transformation
  set(hj_, 'Parent', hjt(ij));
  % Then move joint to its global position
  set( ...
      hjt(ij) ...
    , 'Matrix', tform2tmat(xp.g) ...
  );
  
  %%% Second, handle the body
  % Draw body
  hb_ = draw(ax, b_, t, g0);
  % Set parent of body drawing to its transformation
  set(hb_, 'Parent', hbt(ij));
  % Then move body to its global position
  set( ...
      hbt(ij) ...
    , 'Matrix', tform2tmat(x(ij).g) ...
  );
  
end



%% Make Outputs

% HP = DRAW(___)
if nargout > 0
  hp = hm;
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
