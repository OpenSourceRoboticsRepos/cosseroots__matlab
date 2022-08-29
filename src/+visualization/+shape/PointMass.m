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
    
    
    function hp = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      hp = hggroup(ax, 'Tag', 'PointMass');
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Create point mass
      hs = scatter3( ...
          ax ...
        , NaN, NaN, NaN ...
        , 'filled' ...
        , args.Args{:} ...
      );
      set(hs, 'Parent', hp);
      
      % Redraw object
      redraw(obj, hp, p, R, varargin{:});
      
    end
    
    
    function redrawImpl(obj, hp, p, R, varargin)
      %% REDRAWIMPL
      
      
      
      % Update data
      set( ...
          findobj(hp, 'Type', 'scatter') ...
        , 'XData', p(1) ...
        , 'YData', p(2) ...
        , 'ZData', p(3) ...
      );
    
    end
    
  end
  
end
