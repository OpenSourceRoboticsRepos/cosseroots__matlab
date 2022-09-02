classdef Square < viz.shape.Plate ...
    & geometry.Square
  %% SQUARE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Square(varargin)
      %% SQUARE
      
      
      
      % Construct object
      obj@viz.shape.Plate();
      obj@geometry.Square();
      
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
