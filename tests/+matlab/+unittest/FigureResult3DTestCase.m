classdef FigureResult3DTestCase < matlab.unittest.TestCase
  %% FIGURERESULT3DTESTCASE
  
  
  
  %% TEARDOWN OF EVERY TEST METHOD
  methods ( TestMethodTeardown )
    
    function make3D(obj)
      %% MAKE3D
      
      
      
      % Get figure object
      hf = obj.Figure;
      
      % No need to continue if axes is invalid or does not have anything plotted
      if isempty(hf) || ~isvalid(hf) || isempty(hf.Children)
        return
      end
      
      % Get all axes objects
      axs = findobj(hf, 'type', 'axes');
      
      % If there are none, no need to contineu
      if isempty(axs)
        return
      end
      
      % Make nicer 3D axes of all axes
      set( ...
          axs ...
        , 'DataAspectRatio'   , [ 1 , 1 , 1 ] ...
        , 'PlotBoxAspectRatio', [ 1 , 1 , 1 ] ...
        , 'View'              , [ 7.5 , 30.0 ] ...
      );
      
      axis(axs, 'padded');
      
      drawnow();
      
    end
    
  end
  
end
