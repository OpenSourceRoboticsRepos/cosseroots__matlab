classdef PositionController < robotics.controller.body.BodyController
  %% POSITIONCONTROLLER Control position of a rigid body
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % PID controller
    PID (1, 1) robotics.controller.generic.PID = robotics.controller.generic.PID()
    
  end
  
  
  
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
      
      if ~isfield(pargs, 'SetPoint') || isempty(pargs.SetPoint)
        pargs.SetPoint = zeros(3, 1);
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
      v = step(obj.PID, obj.SetPoint - tform2trans(x.g), options);
      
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
