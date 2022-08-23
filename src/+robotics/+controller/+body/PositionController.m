classdef PositionController < robotics.controller.body.BodyController ...
    & robotics.controller.generic.PID
  %% POSITIONCONTROLLER Control position of a rigid body
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PositionController(varargin)
      %% POSITIONCONTROLLER
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.controller.body.PositionController.parse( ...
          'robotics.controller.body.PositionController' ...
        , varargin{:} ...
      );
      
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
      e = obj.SetPoint - tform2trans(x.g);
      
      % And perform calculation of control command through PID controller
      v = step@robotics.controller.generic.PID(obj, e, options);
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.body.PositionController';
      
    end
    
  end
  
end
