classdef CylindricalTestCase < robotics.joint.rigid.RigidJointTestCase
  %% CYLINDRICALTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    joint = { ...
        robotics.joint.rigid.CylindricalX() ...
      , robotics.joint.rigid.CylindricalY() ...
      , robotics.joint.rigid.CylindricalZ() ...
    };
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUndeformedJoint(obj, joint)
      %% DRAWUNDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = [ 0.00 ; 0.00 ];
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJoint(obj, joint)
      %% DRAWDEFORMEDJOINT
      
      
      
      t = 0.0;
      g = tformunit();
      q = [ pi / 2 ; 2 * 0.34 ];
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawUndeformedJointAtTformrand(obj, joint)
      %% DRAWUNDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = [ 0.00 ; 0.00 ];
      
      draw(joint, t, g, q);
      
    end
    
    
    function drawDeformedJointAtTformrand(obj, joint)
      %% DRAWDEFORMEDJOINTATTFORMRAND
      
      
      
      t = 0.0;
      g = tformrand();
      q = [ pi / 2 ; 2 * 0.34 ];
      
      draw(joint, t, g, q);
      
    end
    
  end
  
end
