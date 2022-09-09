classdef CubeTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% CUBETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCube(obj)
      %% DRAWUNITCUBE
      
      
      
      c = viz.body.Cube();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitCube(obj)
      %% STYLEUNITCUBE
      
      
      
      c = viz.body.Cube();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomCube(obj)
      %% DRAWRANDOMCUBE
      
      
      
      c = viz.body.Cube('S', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
