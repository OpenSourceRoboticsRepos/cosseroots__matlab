classdef VelocityController < robotics.controller.body.BodyController ...
    & robotics.controller.generic.PID
  
  methods
    
    function obj = VelocityController(varargin)
      %% VELOCITYCONTROLLER
      
      
      
      obj@robotics.controller.body.BodyController();
      obj@robotics.controller.generic.PID();
      
      % Set defaults
      set( ...
          obj ...
        , 'SetPoint', zeros(6, 1) ...
        , 'Kp'      , 1.0 ...
        , 'Ti'      , 0.0 ...
        , 'Td'      , 0.0 ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% CONTROLLER METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, bdy, t, x, options)
      %% SETUPIMPL
      
      
      
      setupImpl@robotics.controller.generic.PID(obj, obj.SetPoint, options);
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      resetImpl@robotics.controller.generic.PID(obj);
      
    end
    
    
    function v = stepImpl(obj, bdy, t, x, options)
      %% STEPIMPL
      
      
      
      % And perform calculation of control command through PID controller
      v = stepImpl@robotics.controller.generic.PID(obj, obj.SetPoint - x.eta, options);
      
    end
    
  end
  
end
