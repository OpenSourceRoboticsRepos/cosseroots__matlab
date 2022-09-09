classdef HelicalTestCase < robotics.joint.rigid.RigidJointTestCase
  %% HELICALTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    joint = { ...
        robotics.joint.rigid.HelicalX() ...
      , robotics.joint.rigid.HelicalY() ...
      , robotics.joint.rigid.HelicalZ() ...
    };
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUndeformedJoint(obj, joint)
      %% DRAWUNDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = 0.00;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJoint(obj, joint)
      %% DRAWDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = pi / 2;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawUndeformedJointAtTformrand(obj, joint)
      %% DRAWUNDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = 0.00;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJointAtTformrand(obj, joint)
      %% DRAWDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = pi / 2;
      
      draw(joint, t, g, q);
      
    end
    
  end
  
end
