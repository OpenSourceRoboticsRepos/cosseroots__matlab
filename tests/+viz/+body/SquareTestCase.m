classdef SquareTestCase < viz.body.BodyTestCase ...
    & viz.body.PlanarTestCase
  %% SQUARETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitSquare(obj)
      %% DRAWUNITSQUARE
      
      
      
      c = viz.body.Square();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitSquare(obj)
      %% STYLEUNITSQUARE
      
      
      
      c = viz.body.Square();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomSquare(obj)
      %% DRAWRANDOMSQUARE
      
      
      
      c = viz.body.Square('S', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
