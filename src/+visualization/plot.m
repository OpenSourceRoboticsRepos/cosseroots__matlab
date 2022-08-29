function hp = plot(mdl, q, varargin)
%% PLOT Plot a model given a kinematic state
%
% PLOT(MODEL, Q) plots the kinematic tree model MODEL given its configuration
% state Q.
%
% HP = PLOT(___) returns handles to the plot objects.
%
% Inputs:
%
%   MODEL                   Kinematic tree object.
% 
%   Q                       1xJ joint structure of kinematic tree with fields
%                             q       Px1
%                             qdot    Vx1
%                             qddot   Vx1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-24
% Changelog:
%   2022-08-24
%       * Initial release



%% Parse arguments

% PLOT(MODEL, Q)
% PLOT(MODEL, Q, Name, Value, ...)
narginchk(2, Inf);

% Get axes handle, if exists
[ax, args, nargs] = axescheck(mdl, q, varargin{:});

% PLOT(AX, MODEL, Q)
% PLOT(AX, MODEL, Q, Name, Value, ...)
if ~isempty(ax)
  narginchk(3, Inf);
  
end

% PLOT(___)
% HP = PLOT(___)
nargoutchk(0, 1);

% Pop required arguments off of the list of arguments
mdl = args{1};
q = args{2};
args([1,2]) = [];

% Parse variable argument list
kwargs = KWArgs(args{:});



%% Prepare axis

% New axis object
ax = newplot(ax);

% Check old hold status and make sure we are adding to the axes
if ~ishold(ax)
  coView    = onCleanup(@() viewiso(ax));
  coRelease = onCleanup(@() hold(ax, 'off'));
end
hold(ax, 'on');



%% Algorithm

% Counter of ...
nj = mdl.NJoints;

% Reconstruct states of each body
[x, j] = robotics.kinematics.forward(mdl, 0.0, q);

% A zero state
x0 = robotics.state.kinematics();
g0 = tformunit();

% World state
xw = mdl.World.X0;

% Main group is for the model
hm = hgtransform( ...
    'Parent', ax ...
  , 'Tag', 'Model' ...
);
% Groups for everything plotted
hj = hggroup('Tag', 'Joint', 'Parent', hm);
hb = hggroup('Tag', 'Body', 'Parent', hm);

% Create transformation objects for each body
hbt = arrayfun(@(in) hgtransform(), 1:nj);
hjt = arrayfun(@(in) hgtransform(), 1:nj);
hbp = gobjects(1, nj);
hjp = gobjects(1, nj);

% Loop over each body and plot it
for ij = 1:nj
  % Joint tree configuration
  jt = mdl.Tree(ij);
  
  % Body object, its parent index, and the joint object
  b_ = mdl.Body{ij};
  p = jt.Parent;
  j_ = mdl.Joint{ij};
  
  % Parent is another body
  if p ~= 0
    xp = x(p);
  
  % Parent is world
  else
    xp = xw;
  
  end
  
  %%% First, handle the joint
  % Draw joint
  hjp(ij) = draw(ax, j_, g0, q(ij).q);
  % Set parent of joint drawing to its transformation
  set(hjp(ij), 'Parent', hjt(ij));
  % Then move joint to its global position
  set( ...
      hjt(ij) ...
    , 'Matrix', tform2tmat(xp.g) ...
    , 'Tag', sprintf('Joint%d', ij) ...
  );
  
  %%% Second, handle the body
  % Draw body
  hbp(ij) = draw(ax, b_, g0);
  % Set parent of body drawing to its transformation
  set(hbp(ij), 'Parent', hbt(ij));
  % Then move body to its global position
  set( ...
      hbt(ij) ...
    , 'Matrix', tform2tmat(x(ij).g) ...
    , 'Tag', sprintf('Body%d', ij) ...
  );
  
end

% Set parents of the groups of transformations of joints and bodies
set(hjt, 'Parent', hj);
set(hbt, 'Parent', hb);

% Update drawing
drawnow()


%% Make Outputs

% HP = PLOT(___)
if nargout > 0
  hp = hm;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
