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
        , p(1), p(2), p(3) ...
        , 'filled' ...
        , args.Args{:} ...
      );
      set(hs, 'Parent', hp);
      
    end
    
  end
  
end
