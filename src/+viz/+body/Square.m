classdef Square < viz.body.Plate ...
    & geometry.Square
  %% SQUARE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Square(varargin)
      %% SQUARE
      
      
      
      % Construct object
      obj@viz.body.Plate();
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
