classdef Circle < geometry.Ellipse
  %% CIRCLE
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent )
    
    Radius (1, 1) double
    
    Diameter (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Circle(varargin)
      %% CIRCLE
      
      
      
      % Construct object
      obj@geometry.Ellipse();
      
      % Set defaults
      set( ...
          obj ...
        , 'Radius', 1.0 ...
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
    
    
    function v = get.Diameter(obj)
      %% GET.DIAMETER
      
      
      
      v = 2 * obj.Radius;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Radius(obj, v)
      %% SET.RADIUS
      
      
      
      obj.Dimensions = v .* ones(1, 2);
      
    end
    
    
    function set.Diameter(obj, v)
      %% SET.DIAMETER
      
      
      
      obj.Radius = v / 2;
      
    end
    
  end
  
end
