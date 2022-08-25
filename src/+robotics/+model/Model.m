%#ok<*MCSUP>
classdef Model < handle ...
    & matlab.mixin.SetGet
  %% MODEL
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Scaled Gravity vector
    Gravity (6, 1) double
    
    % Kinematic transformation of world
    World (1, 1)
    
    % Body controllers
    BodyController (1, :) cell
    
    % System controller
    Controller (1, :)
    
    % Additional user data
    UserData (1, 1) struct
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Spatial vector of direction of gravity
    GravityDirection (6, 1) double
    
    % Constant of gravity
    GravityConstant (1, 1) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Body objects
    Body (1, :) cell
    
    % Joint objects
    Joint (1, :) cell
    
    % Kinematic tree
    Tree (1, :) struct
    
    % Initial state of all joints
    Q0 (1, :) struct
    
    % Whether model is floating base or not
    FloatingBase (1, 1) logical
    
    % Number of bodies
    NBodies (1, 1) double
    
    % Number of joints
    NJoints (1, 1) double
    
    % Number of joint DOF
    NQ     (1, 1) double
    NQdot  (1, 1) double
    NQddot (1, 1) double
    
    % Number of variations
    NV (1, 1) double
    
  end
  
  
  
  %% READ-ONLY COUNTERS
  properties ( Dependent )
    
    % Number of body controllers
    NBodyControllers (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Model(varargin)
      %% MODEL
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'Body'            , {} ...
        , 'BodyController'  , {} ...
        , 'Gravity'         , 0.00 * [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Joint'           , {} ...
        , 'UserData'        , struct() ...
        , 'World'           , robotics.body.World() ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
      % Counter of bodies and joints
      obj.NBodies = numel(obj.Body);
      obj.NJoints = numel(obj.Joint);
      
      % Count things
      obj.NQ     = sum(cellfun(@(j) j.NQ    , obj.Joint));
      obj.NQdot  = sum(cellfun(@(j) j.NQdot , obj.Joint));
      obj.NQddot = sum(cellfun(@(j) j.NQddot, obj.Joint));
      obj.NV = obj.NQddot;
      
      % Create array of initial joint values
      obj.Q0 = cellfun(@(j) j.Q0, obj.Joint);
      
      % Ensure world has right sized of variations
      obj.World.vX0 = robotics.state.variation.kinematics( ...
          zeros(6, obj.NV) ...
        , zeros(6, obj.NV) ...
        , zeros(6, obj.NV) ...
      );
      
      % Set floating base property based on type of first joint
      if obj.NJoints && isequal(char(obj.Joint{1}.Code), 'F')
        obj.FloatingBase = true;
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NBodyControllers(obj)
      %% GET.NBODYCONTROLLERS
      
      
      
      v = numel(obj.BodyController);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.GravityDirection(obj)
      %% GET.GRAVITYDIRECTION
      
      
      
      gc = obj.GravityConstant;
      
      if ~isclose(gc, 0)
        v = obj.Gravity ./ gc;
        
      else
        v = zeros(6, 1);
        
      end
      
    end
    
    
    function v = get.GravityConstant(obj)
      %% GET.GRAVITYCONSTANT
      
      
      
      v = norm(obj.Gravity);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Gravity(obj, g)
      %% SET.GRAVITY
      
      
      obj.Gravity = g;
      
      cellfun(@(b) set(b, 'Gravity', g), obj.Body);
      cellfun(@(j) set(j, 'Gravity', g), obj.Joint);
      
    end
    
    
    function set.GravityDirection(obj, gd)
      %% SET.GRAVITYDIRECTION
      
      
      
      % Ensure gravity direction is normalized
      obj.Gravity = obj.GravityConstant .* ( gd ./ norm(gd) );
      
    end
    
    
    function set.GravityConstant(obj, gc)
      %% SET.GRAVITYCONSTANT
      
      
      
      % Ensure gravity points in the original direction but with a different
      % scale
      obj.Gravity = gc .* obj.GravityDirection;
      
    end
    
  end
  
end
