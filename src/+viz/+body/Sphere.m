classdef Sphere < viz.body.Ellipsoid ...
    & geometry.Sphere
  %% SPHERE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Sphere(varargin)
      %% SPHERE
      
      
      
      % Construct object
      obj@viz.body.Ellipsoid();
      obj@geometry.Sphere();
      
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
