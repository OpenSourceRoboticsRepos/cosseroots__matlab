classdef Square < geometry.Plate
  %% SQUARE
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    SideLength (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Square(varargin)
      %% SQUARE
      
      
      
      % Construct object
      obj@geometry.Plate();
      
      % Set defaults
      set( ...
          obj ...
        , 'SideLength', 1.0 ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.SideLength(obj)
      %% GET.SIDELENGTH
      
      
      
      v = obj.Dimensions(1);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.SideLength(obj, v)
      %% SET.SIDELENGTH
      
      
      
      obj.Dimensions = v .* ones(1, 2);
      
    end
    
  end
  
end
