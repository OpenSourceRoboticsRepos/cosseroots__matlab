classdef BallTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% BALLTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitBall(obj)
      %% DRAWUNITBALL
      
      
      
      c = viz.body.Ball();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitBall(obj)
      %% STYLEUNITBALL
      
      
      
      c = viz.body.Ball();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomBall(obj)
      %% DRAWRANDOMBALL
      
      
      
      c = viz.body.Ball('R', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
