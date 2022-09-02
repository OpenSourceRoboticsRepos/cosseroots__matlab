classdef Sphere < geometry.Ellipsoid
  %% SPHERE
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent )
    
    Radius (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Sphere(varargin)
      %% SPHERE
      
      
      
      % Construct object
      obj@geometry.Ellipsoid();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', ones(1, 3) ...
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
    
    function v = get.Radius(obj)
      %% GET.RADIUS
      
      
      
      v = obj.Dimensions(1);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Radius(obj, v)
      %% SET.RADIUS
      
      
      
      obj.Dimensions = v .* ones(1, 3);
      
    end
    
  end
  
end
