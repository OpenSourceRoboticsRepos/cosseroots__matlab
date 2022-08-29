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
      
      
      
      % DRAWIMPL(OBJ, AX)
      % DRAWIMPL(OBJ, AX, [], ___)
      if nargin < 3 || isempty(p)
        p = zeros(3, 1);
      end
      
      % DRAWIMPL(OBJ, AX, P)
      % DRAWIMPL(OBJ, AX, P, [], ___)
      if nargin < 4 || isempty(R)
        R = eye(3, 3);
      end
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Plot surface
      hp = scatter3( ...
          ax ...
        , p(1), p(2), p(3) ...
        , 'filled' ...
        , args.Args{:} ...
      );
      
    end
    
    
    function redrawImpl(obj, ax, p, R, varargin)
      %% REDRAWIMPL
    end
    
  end
  
end
