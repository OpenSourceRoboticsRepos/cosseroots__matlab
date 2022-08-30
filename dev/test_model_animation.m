function test_model_animation()
%% TEST_MODEL_ANIMATION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-24
% Changelog:
%   2022-08-24
%       * Initial release



%% Parse arguments



%% Algorithm

s = rng();
coRng = onCleanup(@() rng(s));
rng(75, 'twister');

mdl = robotics.model.Scissor();
% mdl = robotics.model.NPendulum(4);

% Initial state
q = mdl.Q0;

% Number of time values to animate
tspan = [ 0.0 , 1.0 ];
fps   = 25;

% Time vector
t  = timespace(tspan(1), tspan(end), 1 / fps);
nt = numel(t);

% Create dummy data
for it = 1:nt
  % Random states of joints
  for ij = 1:mdl.NJoints
    switch mdl.Joint{ij}.Code(1)
      case 'C'
        qijt = 2 .* [ pi ; 1.0 ] .* ( rand(2, 1) - 0.5 );

      case 'H'
        qijt = pi .* [ 2.0 ; 0.5 ] .* ( rand(1, 1) - 0.5 );

      case 'P'
        qijt = 2 * 1.0 .* ( rand(1, 1) - 0.5 );

      case 'R'
        qijt = 2 * pi .* ( rand(1, 1) - 0.5 );

      case 'F'
        qijt = tformunit();
        
      otherwise
        qijt = [];

    end
    
    if ~isempty(qijt)
      q(ij).q     = [ q(ij).q     , qijt ];
      q(ij).qdot  = [ q(ij).qdot  , 0 * q(ij).qdot(:,end) ];
      q(ij).qddot = [ q(ij).qddot , 0 * q(ij).qddot(:,end) ];

    end

  end
  
end


hf = figure();
hax = axes('Parent', hf);

ht = visualization.animate(hax, mdl, t, q, 'FPS', fps);

hax.XAxis.Limits = [ -1.25 , +1.25 ];
hax.YAxis.Limits = [ -1.25 , +1.25 ];
hax.ZAxis.Limits = [ -1.25 , +1.25 ];
cosseroots.plot.pretty(hax);
viewdimetric(hax);

start(ht);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
