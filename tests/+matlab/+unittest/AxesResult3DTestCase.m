classdef AxesResult3DTestCase < matlab.unittest.TestCase
  %% AXESRESULT3DTESTCASE
  
  
  
  %% TEARDOWN OF EVERY TEST METHOD
  methods ( TestMethodTeardown )
    
    function make3D(obj)
      %% MAKE3D
      
      
      
      % Bail out if there is no `AXES` property on the current object
      if ~isprop(obj, 'Axes')
        return
      end
      
      % Get axes object
      ax = obj.Axes;
      
      % No need to continue if axes is invalid or does not have anything plotted
      if isempty(ax) || ~isvalid(ax) || isempty(ax.Children)
        return
      end
      
      % Make a nicer 3D axes
      set( ...
          ax ...
        , 'DataAspectRatio'   , [ 1 , 1 , 1 ] ...
        , 'PlotBoxAspectRatio', [ 1 , 1 , 1 ] ...
        , 'View'              , [ 7.5 , 30.0 ] ...
      );
      
      axis(ax, 'padded');
      
      drawnow();
      
    end
    
  end
  
end
