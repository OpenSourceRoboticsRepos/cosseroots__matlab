function hp = redraw(mdl, hp, q, varargin)
%% REDRAW Plot a model given a kinematic state
%
% REDRAW(MODEL, HP, Q) plots the kinematic tree model MODEL given its
% configuration state Q.
%
% REDRAW(___) returns handles to the plot objects.
%
% Inputs:
%
%   MODEL                   Kinematic tree object.
%
%   HP                      Collection of transformation objects from previous
%                           call to VISUALIZATION.DRAW.
% 
%   Q                       1xJ joint structure of kinematic tree with fields
%                             q       Px1
%                             qdot    Vx1
%                             qddot   Vx1
%
% See also:
%   VISUALIZATION.DRAW



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Initial release



%% Parse arguments

% REDRAW(MODEL, HP, Q)
% REDRAW(MODEL, HP, Q, Name, Value, ...)
narginchk(3, Inf);

% DRAW(___)
% HP = DRAW(___)
nargoutchk(0, 1);

% Parse variable argument list
kwargs = KWArgs(varargin{:});



%% Algorithm

% Counter of ...
nj = mdl.NJoints;

% Reconstruct states of each body
x = robotics.kinematics.forward(mdl, 0.0, q);

% A zero state
g0 = tformunit();

% World state
xw = mdl.World.X0;

% Get handles to all joints and all bodies
hj = findobj(hp, 'Tag', 'Joints');
hb = findobj(hp, 'Tag', 'Bodies');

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
  % Find joint transformation object
  hjt_ = findobj(hj, 'Tag', sprintf('Joint%d', ij));
  % Get joint graphics object
  hjp_ = hjt_.Children(1);
  
  % Redraw joint
  redraw(j_, hjp_, g0, q(ij).q);
  
  % Then move joint to its global position
  set( ...
      hjt_ ...
    , 'Matrix', tform2tmat(xp.g) ...
  );
  
  %%% Second, handle the body
  % Find body transformation object
  hbt_ = findobj(hb, 'Tag', sprintf('Body%d', ij));
  % Get body graphics object
  hbp_ = hbt_.Children(1);
  
  % Redraw body
  redraw(b_, hbp_, g0);
  
  % Then move joint to its global position
  set( ...
      hbt_ ...
    , 'Matrix', tform2tmat(x(ij).g) ...
  );
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
