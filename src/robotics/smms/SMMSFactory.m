classdef ( Sealed ) SMMSFactory < handle
  %% SMMSFACTORY
  
  
  
  %% STATIC FACTORY METHODS
  methods ( Static )
    
    function rbt = Scissor()
      %% SCISSOR
      
      
      rbt = SMMS('Name', 'Scissor');
      
      % Dimensions of scissor's arms
      w = 1.000;
      d = 0.100;
      h = 0.050;
      m = 1.00;
      
      body1 = RigidBody( ...
          'Name', 'LeftBlade' ...
        , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
        , 'Mass', m ...
        , 'InertiaTensor', 1 / 12 .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
      );
      body1.Joint = FreeJoint('Name', 'Joint1');
      addBody(rbt, body1, rbt.Ground.Name);
      
      body2 = RigidBody( ...
          'Name', 'RightBlade' ...
        , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
        , 'Mass', m ...
        , 'InertiaTensor', 1 / 12 .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
      );
      body2.Joint = RevoluteJoint.Z('Name', 'Joint2', 'JointToParentTransform', trvec2tform([ 0 ; 0 ; h ]));
      addBody(rbt, body2, body1);
      
    end
    
    
    function rbt = Vee()
      %% VEE
      
      
      rbt = SMMS('Name', 'Vee');
      
      % Dimensions of vee's arms
      w = 1.0;
      d = 0.2;
      h = 0.2;
      m = 1.0;
      
      m1 = 1 * m;
      body1 = RigidBody( ...
          'Name', 'LeftBlade' ...
        , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
        , 'Mass', m1 ...
        , 'InertiaTensor', 1 / 12 * m1 .* diag([ h*h + d*d , w*w + h*h , w*w + d*d ]) ...
      );
      body1.Joint = FreeJoint( ...
          'Name', 'Joint1' ...
        , 'BodyToJointTransform', trvec2tform([ w / 2 , 0.0 , 0.0 ]) ...
      );
      addBody(rbt, body1, rbt.Ground.Name);
      
      m2 = 2 * m;
      body2 = RigidBody( ...
          'Name', 'RightBlade' ...
        , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
        , 'Mass', m2 ...
        , 'InertiaTensor', 1 / 12 * m2 .* diag([ h*h + d*d , w*w + h*h , w*w + d*d ]) ...
      );
      body2.Joint = RevoluteJoint.Z( ...
          'Name', 'Joint2' ...
        , 'BodyToJointTransform', trvec2tform([ w / 2 , 0.0 , 0.0 ]) ...
        , 'ParentToJointTransform', trvec2tform([ -w , 0.0 , 0.0 ]) ...
      );
      addBody(rbt, body2, body1);
      
    end
    
    
    function rbt = NPendulum(nb)
      %% NPENDULUM
      
      
      % NPENDULUM()
      if nargin < 1 || isempty(nb)
        nb = 1;
      end
      
      % Create system
      rbt = SMMS('Name', sprintf('Pendulum%d', nb));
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
            'Name', sprintf('Body%d', ib) ...
          , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
          , 'Mass', m ...
          , 'InertiaTensor', 1 / 12 .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
        );
        
        % Add joint to body
        bdy.Joint = RevoluteJoint.Y( ...
            'Name', sprintf('Joint%d', ib) ...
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
    
    
    function rbt = Manipulator()
      %% MANIPULATOR
      
      
      rbt = SMMS('Name', 'Manipulator');
      
      % TCP body
      w = 0.10;
      d = 0.10;
      h = 0.10;
      m = 1.00;
      
      body1 = RigidBody( ...
          'Name', 'TCP' ...
        , 'Visual', { RigidBodyVisual.cuboid(w, d, h, 'Name', 'Shell') } ...
        , 'Mass', m ...
        , 'InertiaTensor', 1 / 12 .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
        , 'Joint', Rod( ...
            'Name', 'Rod' ...
        ) ...
      );
      addBody(rbt, body1, rbt.Ground.Name);
      
    end
    
  end
  
end
