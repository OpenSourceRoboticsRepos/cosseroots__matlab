function test_body_redraw()
%% TEST_BODY_REDRAW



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

% Create body objects
bs = { ...
    robotics.body.RigidBody.massless() ...
  , robotics.body.RigidBody.unitcuboid() ...
};

t = 0.0;

% Steps to plot
nt = 100;

% Loop over all bodies
for ib = 1:numel(bs)
  % Get body
  b = bs{ib};
  
  % Make some random state
  g0 = tformrand();
  g1 = tformrand();
  
  % New axes object
  hf  = figure();
  hax = axes('Parent', hf);
  
  % Draw body
  hp = draw(hax, b, t, g0);
  % Wrap a transformation around the body
  ht = hgtransform();
  set(hp, 'Parent', ht);
  
  hax.Title.String = class(b);
  cosseroots.plot.pretty();
  viewiso();
  
  % Loop over all times
  for it = 2:nt
    % Interpolate state
    gt = tform( ...
        quatnormalized(lerp(tform2quat(g0), tform2quat(g1), it / nt)) ...
      , lerp(tform2trans(g0), tform2trans(g1), it / nt) ...
    );
    set(ht, 'Matrix', tform2tmat(gt));
  
    % Redraw body
    draw(b, t, gt);
    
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
