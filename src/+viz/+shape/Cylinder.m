classdef Cylinder < viz.shape.CylindricalTube ...
    & geometry.Cylinder
  %% CYLINDER
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylinder(varargin)
      %% CYLINDER
      
      
      
      % Construct object
      obj@viz.shape.CylindricalTube();
      obj@geometry.Cylinder();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      
      end
      
    end
    
  end
  
end
