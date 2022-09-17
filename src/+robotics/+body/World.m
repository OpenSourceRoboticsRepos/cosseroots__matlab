classdef World < robotics.body.Body
  %% WORLD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % World configuration
    G0 (7, 1)
    
    % Variation of world
    vG0 (7, :)
    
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
        ,  'G0', tformzero() ...
        , 'vG0', zeros(7, 0) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
