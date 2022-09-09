classdef EllipsoidTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% ELLIPSOIDTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitEllipsoid(obj)
      %% DRAWUNITELLIPSOID
      
      
      
      c = viz.body.Ellipsoid();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitEllipsoid(obj)
      %% STYLEUNITELLIPSOID
      
      
      
      c = viz.body.Ellipsoid();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomEllipsoid(obj)
      %% DRAWRANDOMELLIPSOID
      
      
      
      c = viz.body.Ellipsoid('Ma', 1 + rand(), 'Mi', 1 + rand(1, 2));
      
      draw(c);
      
    end
    
  end
  
end
