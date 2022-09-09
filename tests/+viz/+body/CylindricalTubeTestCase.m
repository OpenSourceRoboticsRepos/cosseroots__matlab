classdef CylindricalTubeTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% CYLINDRICALTUBETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCylindricalTube(obj)
      %% DRAWUNITCYLINDRICALTUBE
      
      
      
      c = viz.body.CylindricalTube();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitCylindricalTube(obj)
      %% STYLEUNITCYLINDRICALTUBE
      
      
      
      c = viz.body.CylindricalTube();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomCylindricalTube(obj)
      %% DRAWRANDOMCYLINDRICALTUBE
      
      
      
      c = viz.body.CylindricalTube('In', 0.5 + rand(), 'Ou', 1.5 + rand(), 'H', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
