classdef ( Sealed ) SMMSFactory < handle
  %% SMMSFACTORY
  
  
  
  %% STATIC FACTORY METHODS
  methods ( Static )
    
    function rbt = NPendulum(nb)
      %% NPENDULUM
      
      
      
      rbt = SMMS(sprintf('Pendulum%d', nb));
      pname = rbt.Ground.Name;
      
      for ib = 1:nb
        dims = { 1.0 , 0.2 , 0.2 };
        bdy = RigidBody(sprintf('Body%d', ib), 'Visual', { RigidBodyVisual.cuboid('Shell', dims{:}) });
        bdy.Joint = RevoluteJoint.Y(sprintf('Joint%d', ib));
        if ib > 1
          bdy.Joint.JointToParentTransform = trvec2tform([ dims{1} , 0 , 0 ]);
        end
        bdy.Joint.JointToBodyTransform     = trvec2tform([ -dims{1} / 2 , 0 , 0 ]);
        
        addBody(rbt, bdy, pname);
        
        pname = bdy.Name;
        
      end
      
      
      
    end
    
  end
  
end
