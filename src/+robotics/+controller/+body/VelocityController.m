classdef VelocityController < robotics.controller.body.BodyController
  %% VELOCITYCONTROLLER Control velocity of a rigid body
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % PID controller
    PID (1, 1) robotics.controller.generic.PID = robotics.controller.generic.PID()
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = VelocityController(varargin)
      %% VELOCITYCONTROLLER
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.controller.body.VelocityController.parse( ...
          'robotics.controller.body.VelocityController' ...
        , varargin{:} ...
      );
      
      if ~isfield(pargs, 'SetPoint') || isempty(pargs.SetPoint)
        pargs.SetPoint = zeros(6, 1);
      end
      
      obj@robotics.controller.body.BodyController(pargs);
      obj.PID = robotics.controller.generic.PID(pargs);
      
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
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.body.VelocityController';
      
    end
    
  end
  
end
