classdef World < robotics.body.Body
  %% WORLD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % World configuration
    X0 (1, 1) struct
    
    % Variation of world
    vX0 (1, 1) struct
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = World(varargin)
      %% WORLD
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@robotics.body.Body();
      
      % Set defaults
      set( ...
        obj ...
        , 'X0' , robotics.state.kinematics() ...
        , 'vX0', robotics.state.variation.kinematics() ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
