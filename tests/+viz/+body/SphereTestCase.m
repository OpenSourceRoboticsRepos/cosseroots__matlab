classdef SphereTestCase < viz.body.BodyTestCase ...
    & viz.body.SpatialTestCase
  %% CUBETESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitSphere(obj)
      %% DRAWUNITCUBE
      
      
      
      c = viz.body.Sphere();
      
      draw(c, obj.Axes);
      
    end
    
    
    function styleUnitSphere(obj)
      %% STYLEUNITCUBE
      
      
      
      c = viz.body.Sphere();
      
      draw(c, obj.Axes, 'FaceColor', [ 0.000 , 0.447 , 0.741 ] , 'EdgeColor', [ 0.929 , 0.694 , 0.125 ]);
      
    end
    
    
    function drawRandomSphere(obj)
      %% DRAWRANDOMCUBE
      
      
      
      c = viz.body.Sphere('R', 1 + rand());
      
      draw(c);
      
    end
    
  end
  
end
