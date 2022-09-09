classdef CylinderTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% CYLINDERTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCylinder(obj)
      %% DRAWUNITCYLINDER
      
      
      
      c = viz.body.Cylinder();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitCylinder(obj)
      %% STYLEUNITCYLINDER
      
      
      
      c = viz.body.Cylinder();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomCylinder(obj)
      %% DRAWRANDOMCYLINDER
      
      
      
      c = viz.body.Cylinder('R', 1 + rand(), 'H', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
