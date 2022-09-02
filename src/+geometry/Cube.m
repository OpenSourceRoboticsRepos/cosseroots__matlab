classdef Cube < geometry.Cuboid
  %% CUBE
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent )
    
    SideLength (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cube(varargin)
      %% CUBE
      
      
      
      % Construct object
      obj@geometry.Cuboid();
      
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
      
      
      
      obj.Dimensions = v .* ones(1, 3);
      
    end
    
  end
  
end
