classdef AngularVelocityController < robotics.controller.body.BodyController ...
    & robotics.controller.generic.PID
  %% ANGULARVELOCITYCONTROLLER Control angular velocity of a rigid body
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = AngularVelocityController(varargin)
      %% ANGULARVELOCITYCONTROLLER
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.controller.body.AngularVelocityController.parse( ...
          'robotics.controller.body.AngularVelocityController' ...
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
      e = obj.SetPoint - x.eta([1,2,3]);
      
      % And perform calculation of control command through PID controller
      v = [ ...
        step@robotics.controller.generic.PID(obj, e, options) ; ...
        zeros(3, 1) ; ...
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
