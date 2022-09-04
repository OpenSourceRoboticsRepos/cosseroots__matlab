classdef CuboidTestCase < robotics.body.BodyTestCase
  %% CUBOIDTESTCASE
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawUnitCuboidAtTformunit(obj)
      %% DRAWUNITCUBOIDATTFORMUNIT
      
      
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformunit();
      
      draw(b, t, g);
      
    end
    
    
    function drawUnitCuboidAtTformrand(obj)
      %% DRAWUNITCUBOIDATTFORMRAND
      
      
      
      b = robotics.body.Cuboid(1, 1, 1, 1);
      
      t = 0.0;
      g = tformrand();
      
      draw(b, t, g);
      
    end
    
    
    function drawUnitCuboiWithStyle(obj)
      %% DRAWUNITCUBOIWITHSTYLE
      
      
      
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
  
  
  
  %% TEARDOWN OF TEST METHODS
  methods ( TestMethodTeardown )
    
    function drawAxes(obj)
      %% DRAWAXES
      
      
      
      % Bail out if there is no figure
      if isempty(obj.Figure)
        return
      end
      
      % Get axes
      ax = findobj(obj.Figure, 'type', 'axes');
      
      % If there are no axes, bail out
      if isempty(ax)
        return
      end
      
      set( ...
          ax ...
        , 'DataAspectRatio', [ 1 , 1 , 1 ] ...
        , 'PlotBoxAspectRatio', [ 1 , 1 , 1 ] ...
        , 'View', [ 7.5 , 30.0 ] ...
      );
      
      axis(ax, 'padded');
      
      drawnow();
      
    end
    
  end
  
end
