classdef Circle < viz.body.Ellipse ...
    & geometry.Circle
  %% CIRCLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Circle(varargin)
      %% CIRCLE
      
      
      
      % Construct object
      obj@viz.body.Ellipse();
      obj@geometry.Circle();
      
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
