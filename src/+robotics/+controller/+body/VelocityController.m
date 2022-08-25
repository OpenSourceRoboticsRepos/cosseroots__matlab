classdef VelocityController < robotics.controller.body.BodyController
  %% VELOCITYCONTROLLER Control velocity of a rigid body
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % PID controller
    PID (1, 1)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = VelocityController(varargin)
      %% VELOCITYCONTROLLER
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Set defaults
      set( ...
          obj ...
        , 'PID'     , robotics.controller.generic.PID() ...
        , 'SetPoint', zeros(6, 1) ...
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
      
      
      
      setup(obj.PID, zeros(3, 1), options);
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      reset(obj.PID);
      
    end
    
    
    function v = stepImpl(obj, bdy, t, x, options)
      %% STEPIMPL
      
      
      
      % And perform calculation of control command through PID controller
      v = step(obj.PID, obj.SetPoint - x.eta, options);
      
    end
    
  end
  
end
