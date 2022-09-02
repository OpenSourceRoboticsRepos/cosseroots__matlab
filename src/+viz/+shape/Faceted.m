classdef ( Abstract ) Faceted < viz.shape.Shape
  %% FACETED
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Number of faces to draw geometry with
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Faceted()
      %% FACETED
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      
      % Set defaults
      set( ...
          obj ...
        , 'NFaces', 13 ...
      );
      
    end
    
  end
  
end
