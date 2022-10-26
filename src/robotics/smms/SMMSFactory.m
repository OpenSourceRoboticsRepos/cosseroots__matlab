classdef ( Sealed ) SMMSFactory < handle
  %% SMMSFACTORY
  
  
  
  %% STATIC FACTORY METHODS
  methods ( Static )
    
    function rbt = NPendulum(nb)
      %% NPENDULUM
      
      
      
      % Create system
      rbt = SMMS(sprintf('Pendulum%d', nb));
      pname = rbt.Ground.Name;
      
      % Dimensions of rigid body
      w = 1.0;
      d = 0.2;
      h = 0.2;
      
      % Loop over each body to create
      for ib = 1:nb
        % Body mass
        m = 1.0;
        
        % Create body
        bdy = RigidBody( ...
            sprintf('Body%d', ib) ...
          , 'Visual', { RigidBodyVisual.cuboid('Shell', w, d, h) } ...
          , 'Mass', m ...
          , 'InertiaTensor', 1 / 12 .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
        );
        
        % Add joint to body
        bdy.Joint = RevoluteJoint.Y( ...
            sprintf('Joint%d', ib) ...
          , 'PositionLimits', [ -pi , +pi ] ...
        );
        
        % If we are looking at any BUT the first body
        if ib > 1
          % Offset of joint with respect to the parent body's joint
          bdy.Joint.JointToParentTransform = trvec2tform([ w , 0 , 0 ]);
        end
        % Make sure joint is offset with respect to the body's frame
        bdy.Joint.JointToBodyTransform     = trvec2tform([ -w / 2 , 0 , 0 ]);
        
        % Finally, add body to the system
        addBody(rbt, bdy, pname);
        
        % And store the body's name as the new parent body name
        pname = bdy.Name;
        
      end
      
    end
    
  end
  
end
