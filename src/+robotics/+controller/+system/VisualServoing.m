classdef VisualServoing < robotics.controller.system.SystemController
  %% VISUALSERVOING
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Visual servoing scaling factor
    Lambda (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = VisualServoing(varargin)
      %% VISUALSERVOING
      
      
      
      obj@robotics.controller.system.SystemController();
      
      % Set defaults
      set( ...
          obj ...
        , 'Lambda', 1.0 ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
