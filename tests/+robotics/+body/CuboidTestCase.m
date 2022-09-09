classdef CuboidTestCase < robotics.body.BodyTestCase
  %% CUBOIDTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCuboidAtTformunit(obj)
      %% DRAWUNITCUBOIDATTFORMUNIT
      
      
      
      prepareAxes(obj);
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformunit();
      
      draw(b, t, g);
      
    end
    
    
    function drawUnitCuboidAtTformrand(obj)
      %% DRAWUNITCUBOIDATTFORMRAND
      
      
      
      prepareAxes(obj);
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformrand();
      
      draw(b, t, g);
      
    end
    
    
    function drawUnitCuboiWithStyle(obj)
      %% DRAWUNITCUBOIWITHSTYLE
      
      
      
      prepareAxes(obj);
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformrand();
      
      draw(b, t, g ...
        , 'FaceColor', [ 0.000 , 0.447 , 0.741 ] ...
        , 'EdgeColor', [ 0.929 , 0.692 , 0.125 ] ...
      );
      
    end
    
    
    function drawUnitCuboidIntoSpecificAxes(obj)
      %% DRAWUNITCUBOIDINTOSPECIFICAXES
      
      
      
      hax = [ ...
          subplot(2, 2, 1, 'Parent', obj.Figure) ...
        , subplot(2, 2, 2, 'Parent', obj.Figure) ...
        , subplot(2, 2, 3, 'Parent', obj.Figure) ...
        , subplot(2, 2, 4, 'Parent', obj.Figure) ...
      ];
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformrand();
      
      draw(b, hax(2), t, g ...
        , 'FaceColor', [ 0.000 , 0.447 , 0.741 ] ...
        , 'EdgeColor', [ 0.929 , 0.692 , 0.125 ] ...
      );
      
    end
    
  end
  
end
