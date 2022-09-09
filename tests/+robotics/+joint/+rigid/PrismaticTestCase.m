classdef PrismaticTestCase < robotics.joint.rigid.RigidJointTestCase
  %% PRISMATICTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    joint = { ...
        robotics.joint.rigid.PrismaticX() ...
      , robotics.joint.rigid.PrismaticY() ...
      , robotics.joint.rigid.PrismaticZ() ...
    };
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUndeformedJoint(obj, joint)
      %% DRAWUNDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = 0;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJoint(obj, joint)
      %% DRAWDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = 2 * 0.34;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawUndeformedJointAtTformrand(obj, joint)
      %% DRAWUNDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = 0;
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJointAtTformrand(obj, joint)
      %% DRAWDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = 2 * 0.34;
      
      draw(joint, t, g, q);
      
    end
    
  end
  
end
