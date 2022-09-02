classdef Cube < viz.shape.Cuboid ...
    & geometry.Cube
  %% CUBE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cube(varargin)
      %% CUBE
      
      
      
      % Construct object
      obj@viz.shape.Cuboid();
      obj@geometry.Cube();
      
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
