classdef Ellipse < viz.body.Body ...
    & viz.body.Faceted ...
    & viz.body.Planar ...
    & geometry.Ellipse
  %% ELLIPSE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Ellipse(varargin)
      %% ELLIPSE
      
      
      
      % Construct object
      obj@viz.body.Body();
      obj@viz.body.Faceted();
      obj@viz.body.Planar();
      obj@geometry.Ellipse();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      
      end
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1:obj.NFaces;
    
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Number of faces to draw
      n = obj.NFaces;
      
      % Angle of rotation
      phi = reshape(linspace(0, 2 * pi, n + 1), [], 1);
      phi(end) = [];
      
      % Build coordinates
      v = [ cos(phi) , sin(phi) , zeros(n, 1) ] .* repmat([ obj.Dimensions , 0 ], n, 1);
    
    end
    
  end
  
end
