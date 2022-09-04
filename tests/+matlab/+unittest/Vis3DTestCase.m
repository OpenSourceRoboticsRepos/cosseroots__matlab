classdef ( Abstract ) Vis3DTestCase < matlab.unittest.TestCase
  %% VIS3DTESTCASE
  
  
  
  %% TEARDOWN OF TEST METHOD
  methods ( TestMethodTeardown )
    
    function makeVis3D(obj)
      %% MAKEVIS3D
      
      
      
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
