classdef Plate < viz.shape.Shape ...
    & viz.shape.Faceted ...
    & viz.shape.Planar ...
    & geometry.Plate
  %% PLATE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Plate(varargin)
      %% PLATE
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      obj@viz.shape.Faceted();
      obj@viz.shape.Planar();
      obj@geometry.Plate();
      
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
      
      
      
      f = [ 1 , 2 , 3 , 4 ];
    
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Build coordinates
      v = [ ...
        -1 , +1 ; ...
        +1 , +1 ; ...
        +1 , -1 ; ...
        -1 , -1 ; ...
      ] .* repmat(obj.Dimensions / 2, 4, 1);
    
    end
    
  end
  
end
