classdef EllipseTestCase < viz.body.BodyTestCase ...
    & viz.body.PlanarTestCase
  %% ELLIPSETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitEllipse(obj)
      %% DRAWUNITELLIPSE
      
      
      
      c = viz.body.Ellipse();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitEllipse(obj)
      %% STYLEUNITELLIPSE
      
      
      
      c = viz.body.Ellipse();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomEllipse(obj)
      %% DRAWRANDOMELLIPSE
      
      
      
      c = viz.body.Ellipse('Ma', 1 + rand(), 'Mi', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
