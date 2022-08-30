function test_model_plot()
%% TEST_MODEL_PLOT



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

hf = figure();
hax = axes('Parent', hf);

t = 0.0;s
q = mdl.Q0;

% Random states of joints
for ij = 1:mdl.NJoints
  if     isa(mdl.Joint{ij}, 'robotics.joint.rigid.Cylindrical')
    q(ij).q = 2 .* [ pi ; 1.0 ] .* ( rand(2, 1) - 0.5 );
    
  elseif isa(mdl.Joint{ij}, 'robotics.joint.rigid.Helical')
    q(ij).q = pi .* [ 2.0 ; 0.5 ] .* ( rand(1, 1) - 0.5 );
    
  elseif isa(mdl.Joint{ij}, 'robotics.joint.rigid.Prismatic')
    q(ij).q = 2 * 1.0 .* ( rand(1, 1) - 0.5 );
    
  elseif isa(mdl.Joint{ij}, 'robotics.joint.rigid.Revolute')
    q(ij).q = 2 * pi .* ( rand(1, 1) - 0.5 );
    
  elseif isa(mdl.Joint{ij}, 'robotics.joint.rigid.Free')
%     q(ij).q = tformrand();
    
  end
  
end

hp = visualization.draw(hax, mdl, t, q)
cosseroots.plot.pretty();
viewiso();
pbaspect([ 1 , 1 , 1 ]);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
