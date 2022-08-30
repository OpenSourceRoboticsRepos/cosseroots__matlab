function test_joint_redraw()
%% TEST_JOINT_REDRAW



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
    robotics.joint.rigid.CylindricalX() ...   %  1
  , robotics.joint.rigid.CylindricalY() ...   %  2
  , robotics.joint.rigid.CylindricalZ() ...   %  3
  , robotics.joint.rigid.Free() ...           %  4
  , robotics.joint.rigid.HelicalX() ...       %  5
  , robotics.joint.rigid.HelicalY() ...       %  6
  , robotics.joint.rigid.HelicalZ() ...       %  7
  , robotics.joint.rigid.PrismaticX() ...     %  8
  , robotics.joint.rigid.PrismaticY() ...     %  9
  , robotics.joint.rigid.PrismaticZ() ...     % 10
  , robotics.joint.rigid.RevoluteX() ...      % 11
  , robotics.joint.rigid.RevoluteY() ...      % 12
  , robotics.joint.rigid.RevoluteZ() ...      % 13
  , robotics.joint.rigid.Spherical() ...      % 14
};

% Position at which to draw joint
g = tformunit();

% Steps to plot
nt = 50;

% Loop over all joints
for ij = 1:numel(js)
  % Pick a random joint
  j = js{ij};

  % Initial value of joint
  q0 = zeros(j.NQ, 1);

  % Final value of joint
  switch j.Code(1)
    case 'C'
      q1 = 2 .* [ pi ; 1.0 ] .* ( rand(2, 1) - 0.5 );

    case 'F'
      q0 = tformunit();
      q1 = tformrand();

    case 'H'
      q1 = pi .* 2.0 .* ( rand(1, 1) - 0.5 );

    case 'P'
      q1 = 2 * 1.0 .* ( rand(1, 1) - 0.5 );

    case 'R'
      q1 = 2 * pi .* ( rand(1, 1) - 0.5 );

    case 'S'
      q0 = quatunit();
      q1 = quatrand();

  end

  % New axes object
  hf  = figure();
  hax = axes('Parent', hf);

  % Draw joint
  draw(hax, j, g, q0);

  % Make plot pretty
  hax.Title.String = j.Code;
  hax.XAxis.Limits = [ -2.0 , +2.0 ];
  hax.YAxis.Limits = [ -2.0 , +2.0 ];
  hax.ZAxis.Limits = [ -2.0 , +2.0 ];
  cosseroots.plot.pretty(hax);
  viewdimetric(hax);

  % Loop over all joints
  for it = 2:nt
    % Interpolate joint state
    qj = lerp(q0, q1, it / nt);
    
    % Ensure interpolation for a free and spherical joint is a proper quaternion
    if isequal(char(j.Code(1)), 'F') || isequal(char(j.Code(1)), 'S')
      qj([1,2,3,4]) = quatnormalized(qj([1,2,3,4]));
    end

    % Draw joint
    draw(j, g, qj);

    drawnow();
    pause(1 * 1e-3);

  end

  drawnow();
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
