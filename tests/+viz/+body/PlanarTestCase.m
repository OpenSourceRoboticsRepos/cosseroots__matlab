classdef ( Abstract ) PlanarTestCase < viz.body.BodyTestCase
  %% PLANARTESTCASE
  
  
  
  %% TEST CLASS SETUP
  methods ( TestMethodTeardown )
    
    function setViewport(obj)
      %% SETVIEWPORT
      
      
      
      set( ...
          obj.Axes ...
        , 'XLimSpec'          , 'padded' ...
        , 'YLimSpec'          , 'padded' ...
        , 'DataAspectRatio'   , [ 1 , 1 , 1 ] ...
        , 'PlotBoxAspectRatio', [ 1 , 1 , 1 ] ...
        , 'View'              , [ 0.0 , 90.0 ] ...
      );
      
    end
    
  end
  
end
