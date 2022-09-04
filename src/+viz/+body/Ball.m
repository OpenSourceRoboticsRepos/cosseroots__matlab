classdef Ball < viz.body.Ellipsoid ...
    & geometry.Ball
  %% BALL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Ball(varargin)
      %% BALL
      
      
      
      % Construct object
      obj@viz.body.Ellipsoid();
      obj@geometry.Ball();
      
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
