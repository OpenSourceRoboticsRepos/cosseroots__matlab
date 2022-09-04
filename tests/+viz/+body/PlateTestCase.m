classdef PlateTestCase < viz.body.BodyTestCase ...
    & viz.body.PlanarTestCase
  %% PLATETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitPlate(obj)
      %% DRAWUNITPLATE
      
      
      
      c = viz.body.Plate();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitPlate(obj)
      %% STYLEUNITPLATE
      
      
      
      c = viz.body.Plate();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomPlate(obj)
      %% DRAWRANDOMPLATE
      
      
      
      c = viz.body.Plate('W', 1 + rand(), 'H', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
