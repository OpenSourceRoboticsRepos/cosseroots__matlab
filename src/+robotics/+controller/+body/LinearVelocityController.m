classdef LinearVelocityController < robotics.controller.body.BodyController ...
    & robotics.controller.generic.PID
  %% LINEARVELOCITYCONTROLLER Control linear velocity of a rigid body
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = LinearVelocityController(varargin)
      %% LINEARVELOCITYCONTROLLER
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.controller.body.LinearVelocityController.parse( ...
          'robotics.controller.body.LinearVelocityController' ...
        , varargin{:} ...
      );
      
      if ~isfield(pargs, 'SetPoint') || isempty(pargs.SetPoint)
        pargs.SetPoint = zeros(3, 1);
      end
      
      obj@robotics.controller.body.BodyController(pargs);
      obj@robotics.controller.generic.PID(pargs);
      
    end
    
  end
  
  
  
  %% CONTROLLER METHODS
  methods
    
    function setup(obj)
      %% SETUP
      
      
      
      setup@robotics.controller.body.BodyController(obj);
      setup@robotics.controller.generic.PID(obj);
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      reset@robotics.controller.body.BodyController(obj);
      reset@robotics.controller.generic.PID(obj);
      
    end
    
    
    function v = step(obj, bdy, t, x, options)
      %% STEP
      
      
      
      % Calculate error
      e = obj.SetPoint - x.eta([4,5,6]);
      
      % And perform calculation of control command through PID controller
      v = [ ...
        zeros(3, 1) ; ...
        step@robotics.controller.generic.PID(obj, e, options) ; ...
      ];
      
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
