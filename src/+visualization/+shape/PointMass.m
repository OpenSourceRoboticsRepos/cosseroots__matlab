classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) PointMass < visualization.shape.SpatialShape
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PointMass()
      %% POINTMASS
      
      
      
      obj@visualization.shape.SpatialShape();
      
    end
    
  end
  
  
  
  %% GEOMETRY PROPERTIES
  methods ( Access = protected )
  
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      it = zeros(3, 3);
      
    end
    
    
    function canvasImpl(obj, ax, varargin)
      %% DRAWIMPL
      
      
      
      % Create canvas
      obj.Canvas = scatter3( ...
          ax ...
        , NaN, NaN, NaN ...
        , 36 ...
        , [ 0.00 , 0.447 , 0.741 ] ...
        , 'filled' ...
      );
      
    end
    
    
    function drawImpl(obj, p, R, varargin)
      %% DRAWIMPL
      
      
      
      % Update canvas
      set( ...
          obj.Canvas ...
        , 'XData', p(1) ...
        , 'YData', p(2) ...
        , 'ZData', p(3) ...
      );
      
    end
    
  end
  
end
