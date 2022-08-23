%#ok<*MCSUP>
classdef Model < handle ...
    & matlab.mixin.Copyable
  %% MODEL
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Spatial vector of direction of gravity
    GravityDirection (6, 1) double = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ]
    
    % Constant of gravity
    GravityConstant (1, 1) double = 9.81
    
    % Kinematic transformation of world
    World (1, 1) robotics.body.World = robotics.body.World()
    
    % Body controllers
    BodyController (1, :) robotics.controller.body.BodyController = robotics.controller.body.BodyController.empty(1, 0)
    
    % System controller
    Controller (1, :) robotics.controller.system.SystemController
    
    % Additional user data
    UserData (1, 1) struct = struct()
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Body objects
    Body (1, :) robotics.body.Body = robotics.body.Body.empty(1, 0)
    
    % Joint objects
    Joint (1, :) robotics.joint.Joint = robotics.joint.Joint.empty(1, 0)
    
    % Kinematic tree
    Tree struct = struct()
    
    % Initial state of all joints
    Q0% (1, :) struct
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Number of bodies
    NBodies (1, 1) double
    
    % Number of body controllers
    NBodyControllers (1, 1) double
    
    % Number of joints
    NJoints (1, 1) double
    
    % Number of joint DOF
    NQ     (1, 1) double
    NQdot  (1, 1) double
    NQddot (1, 1) double
    
    % Number of variations
    NV (1, 1) double
    
    % Two dependent variables for one base truth
    FloatingBase (1, 1) logical
    FixedBase (1, 1) logical
    
  end
  
  
  
  %% HIDDEN PROPERTIES
  properties ( Hidden , SetAccess = protected )
    
    % Flag if system is free-floating or not
    FloatingBase_ (1, 1) logical = true
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Model(varargin)
      %% MODEL
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs] = robotics.model.Model.parse( ...
          robotics.model.Model.inputParser() ...
        , varargin{:} ....
      );
      
      % Call parent constructors
      obj@handle();
      obj@matlab.mixin.Copyable();
      
      % Set most important properties
      obj.FloatingBase_ = args.FloatingBase;
      obj.Body          = args.Body;
      obj.Joint         = args.Joint;
      obj.Tree          = args.Tree;
      
      % Set world definition
      obj.GravityConstant  = args.GravityConstant;
      obj.GravityDirection = args.GravityDirection;
      
      % Set controllers
      obj.BodyController = args.BodyController;
      if ~isempty(args.Controller)
        obj.Controller = args.Controller;
      end
      
      % Create array of joint initial values
      obj.Q0    = [ obj.Joint.Q0 ];
      % And assign world frame
      obj.World = args.World;
      obj.World.vX0 = robotics.state.variation.kinematics( ...
          zeros(6, obj.NV) ...
        , zeros(6, obj.NV) ...
        , zeros(6, obj.NV) ...
      );
      
      % Additional data store as user data
      obj.UserData = pargs;
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.FloatingBase(obj)
      %% GET.FLOATINGBASE
      
      
      
      v = obj.FloatingBase_;
      
    end
    
    
    function v = get.FixedBase(obj)
      %% GET.FIXEDBASE
      
      
      
      v = ~obj.FloatingBase_;
      
    end
    
    
    function v = get.NBodies(obj)
      %% GET.NBODIES
      
      
      
      v = numel(obj.Body);
      
    end
    
    
    function v = get.NBodyControllers(obj)
      %% GET.NBODYCONTROLLERS
      
      
      
      v = numel(obj.BodyController);
      
    end
    
    
    function v = get.NJoints(obj)
      %% GET.NJOINTS
      
      
      
      v = numel(obj.Joint);
      
    end
    
    
    function v = get.NQ(obj)
      %% GET.NQ
      
      
      
      v = sum([ obj.Joint.NQ ]);
      
    end
    
    
    function v = get.NQdot(obj)
      %% GET.NQDOT
      
      
      
      v = sum([ obj.Joint.NQdot ]);
      
    end
    
    
    function v = get.NQddot(obj)
      %% GET.NQDDOT
      
      
      
      v = sum([ obj.Joint.NQddot ]);
      
    end
    
    
    function v = get.NV(obj)
      %% GET.NV
      
      
      
      v = obj.NQddot;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.GravityDirection(obj, g)
      %% SET.GRAVITYDIRECTION
      
      
      
      % Set for system
      obj.GravityDirection = g;
      
      % Set for every body
      for body = obj.Body
        body.GravityDirection = g;
      end
      
      % Set for every joint
      for joint = obj.Joint
        joint.GravityDirection = g;
      end
      
    end
    
    
    function set.GravityConstant(obj, gc)
      %% SET.GravityConstant
      
      
      
      % Set for systme
      obj.GravityConstant = gc;
      
      % Set for every body
      for body = obj.Body
        body.GravityConstant = gc;
        
      end
      
      % Set for every joint
      for joint = obj.Joint
        joint.GravityConstant = gc;
        
      end
      
    end
    
  end
  
  
  
  %% STATIC PROTECTED METHODS
  methods ( Static, Access = protected )
    
    function [args, pargs, nargs] = parse(ip, varargin)
      %% PARSE
      
      
      
      narginchk(1, Inf);
      nargoutchk(0, 3);
      
      parse(ip, varargin{:});
      
      args  = ip.Results;
      pargs = ip.Unmatched;
      nargs = numel(fieldnames(args));
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      addParameter(ip, 'Body', robotics.body.Body.empty(1, 0));
      addParameter(ip, 'BodyController', robotics.controller.body.BodyController.empty(1, 0));
      addParameter(ip, 'Controller', []);
      addParameter(ip, 'FloatingBase', true);
      addParameter(ip, 'GravityConstant', 9.81);
      addParameter(ip, 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ]);
      addParameter(ip, 'Joint', robotics.joint.Joint.empty(1, 0));
      addParameter(ip, 'Tree', struct());
      addParameter(ip, 'World', robotics.body.World());
      
      ip.FunctionName    = 'robotics.model.Model';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
