function hp = redraw(mdl, hp, t, q, varargin)
%% REDRAW Plot a model given a kinematic state
%
% REDRAW(MODEL, HP, T, Q) plots the kinematic tree model MODEL given its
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

% REDRAW(MODEL, HP, T, Q)
% REDRAW(MODEL, HP, T, Q, Name, Value, ...)
narginchk(4, Inf);

% DRAW(___)
% HP = DRAW(___)
nargoutchk(0, 1);

% Parse variable argument list
kwargs = KWArgs(varargin{:});



%% Algorithm

% Counter of ...
nj = mdl.NJoints;

% Reconstruct states of each body
x = robotics.kinematics.forward(mdl, t, q);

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
  
  % Parent is world
  if p == 0
    xp = xw;
  
  % Parent is another body
  else
    xp = x(p);
  
  end
  
  %%% First, handle the joint
  % Find joint transformation object
  hjt_ = findobj(hj, 'Tag', sprintf('Joint%d', ij));
  % Redraw joint
  draw(j_, t, g0, q(ij).q);
  % Then move joint to its global position
  set( ...
      hjt_ ...
    , 'Matrix', tform2tmat(xp.g) ...
  );
  
  %%% Second, handle the body
  % Find body transformation object
  hbt_ = findobj(hb, 'Tag', sprintf('Body%d', ij));
  % Redraw body
  draw(b_, t, g0);
  % Then move bod to its global position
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
