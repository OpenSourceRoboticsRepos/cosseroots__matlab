classdef Cuboid < viz.shape.Shape ...
    & viz.shape.Faceted ...
    & viz.shape.Spatial ...
    & geometry.Cuboid
  %% CUBOID
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cuboid(varargin)
      %% CUBOID
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      obj@viz.shape.Faceted();
      obj@viz.shape.Spatial();
      obj@geometry.Cuboid();
      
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
      
      
      
      f = [ ...
        1 , 2 , 3 , 4 ; ...
        1 , 2 , 6 , 5 ; ...
        2 , 3 , 7 , 6 ; ...
        3 , 4 , 8 , 7 ; ...
        4 , 1 , 5 , 8 ; ...
        5 , 6 , 7 , 8 ; ...
      ];
    
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Build coordinates
      v = [ ...
        -1 , +1 , -1 ; ...
        +1 , +1 , -1 ; ...
        +1 , -1 , -1 ; ...
        -1 , -1 , -1 ; ...
        -1 , +1 , +1 ; ...
        +1 , +1 , +1 ; ...
        +1 , -1 , +1 ; ...
        -1 , -1 , +1 ; ...
      ] .* repmat(obj.Dimensions ./ 2, 8, 1);
    
    end
    
  end
  
end
