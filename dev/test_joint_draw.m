function test_joint_draw()
%% TEST_JOINT_DRAW



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Initial release



%% Parse arguments



%% Algorithm

% Setup random number generator
s = rng();
coRng = onCleanup(@() rng(s));
rng(123, 'twister');

% Create joint objects
js = { ...
    robotics.joint.rigid.CylindricalX() ...
  , robotics.joint.rigid.CylindricalY() ...
  , robotics.joint.rigid.CylindricalZ() ...
  , robotics.joint.rigid.Free() ...
  , robotics.joint.rigid.HelicalX() ...
  , robotics.joint.rigid.HelicalY() ...
  , robotics.joint.rigid.HelicalZ() ...
  , robotics.joint.rigid.PrismaticX() ...
  , robotics.joint.rigid.PrismaticY() ...
  , robotics.joint.rigid.PrismaticZ() ...
  , robotics.joint.rigid.RevoluteX() ...
  , robotics.joint.rigid.RevoluteY() ...
  , robotics.joint.rigid.RevoluteZ() ...
  , robotics.joint.rigid.Spherical() ...
};

% Position at which to draw joint
g = tformunit();

% Loop over all joints
for ij = 1:numel(js)
  % Get joint
  j = js{ij};
  
  % Make some random state
  if     isa(j, 'robotics.joint.rigid.Cylindrical')
    q = 2 .* [ pi ; 1.0 ] .* ( rand(2, 1) - 0.5 );
    
  elseif isa(j, 'robotics.joint.rigid.Helical')
    q = pi .* 2.0 .* ( rand(1, 1) - 0.5 );
    
  elseif isa(j, 'robotics.joint.rigid.Prismatic')
    q = 2 * 1.0 .* ( rand(1, 1) - 0.5 );
    
  elseif isa(j, 'robotics.joint.rigid.Revolute')
    q = 2 * pi .* ( rand(1, 1) - 0.5 );
    
  elseif isa(j, 'robotics.joint.rigid.Free')
    q = tformrand();
  
  elseif isa(j, 'robotics.joint.rigid.Spherical')
    q = quatrand();
  
  else
    q = j.Q0;
    
  end
  
  % New axes object
  hf  = figure();
  hax = axes('Parent', hf);
  
  % Draw joint
  draw(hax, j, g, q);
  hax.Title.String = j.Code;
  hat = annotation( ...
      hf ...
    , 'textbox' , [ 0.9 , 0.5 , 0.1 , 0.2 ] ...
    , 'String', arrayfun(@(ind) sprintf('q(%d) = %.3f', ind, q(ind)), 1:numel(q), 'UniformOutput', false) .' ...
    , 'EdgeColor','none' ...
  );
  hat.Interpreter = 'latex';
  hat.FontSize    = 10;
  cosseroots.plot.pretty();
  viewiso();
  
  drawnow();
  
end

drawnow();



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
