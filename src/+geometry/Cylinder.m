classdef Cylinder < geometry.CylindricalTube
  %% CYLINDER
  %
  %   InnerRadius
  %
  %   OuterRadius
  %
  %   Height
  %
  %   Radius
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent )
    
    Radius (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylinder(varargin)
      %% CYLINDER
      
      
      
      % Construct object
      obj@geometry.CylindricalTube();
      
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
      
      
      
      v = obj.Dimensions(2);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Radius(obj, v)
      %% SET.RADIUS
      
      
      
      obj.Dimensions(1) = 0.0;
      obj.Dimensions(2) = v;
      
    end
    
  end
  
end
