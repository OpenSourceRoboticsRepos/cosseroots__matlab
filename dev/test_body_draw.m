function test_body_draw()
%% TEST_BODY_DRAW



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

% Loop over all bodies
for ib = 1:numel(bs)
  % Get body
  b = bs{ib};
  
  % Make some random state
  g = tformrand();
  
  % New axes object
  hf  = figure();
  hax = axes('Parent', hf);
  
  % Draw joint
  draw(hax, b, t, g);
  hax.Title.String = class(b);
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
