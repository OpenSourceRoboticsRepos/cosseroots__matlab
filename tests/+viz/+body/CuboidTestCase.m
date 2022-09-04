classdef CuboidTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% CUBOIDTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCuboid(obj)
      %% DRAWUNITCUBOID
      
      
      
      c = viz.body.Cuboid();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitCuboid(obj)
      %% STYLEUNITCUBOID
      
      
      
      c = viz.body.Cuboid();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomCuboid(obj)
      %% DRAWRANDOMCUBOID
      
      
      
      c = viz.body.Cuboid('W', 1 + rand(), 'D', 1 + rand(), 'H', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
