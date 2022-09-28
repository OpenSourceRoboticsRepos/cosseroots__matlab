classdef Plate < viz.body.Body ...
    & viz.body.Faceted ...
    & viz.body.Planar ...
    & geometry.Plate
  %% PLATE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Plate(varargin)
      %% PLATE
      
      
      
      % Construct object
      obj@viz.body.Body();
      obj@viz.body.Faceted();
      obj@viz.body.Planar();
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
        -1 , +1 , 0 ; ...
        +1 , +1 , 0 ; ...
        +1 , -1 , 0 ; ...
        -1 , -1 , 0 ; ...
      ] .* repmat([ obj.Dimensions , 0 ] / 2, 4, 1);
    
    end
    
  end
  
end
