classdef RigidBody < robotics.body.Body
  %% RIGIDBODY
  %
  %   Geometry
  %
  %   Mass
  %
  %   MassMatrix
  %
  %   MomentOfInertia               
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Function handle to evaluate external forces
    ExternalForce (1, 1) robotics.force.Force = robotics.force.Gravity();
    
    % Geometry object
    Geometry (1, 1) geometry.SpatialGeometry
    
    % Scalar mass
    Mass (1, 1) double = 1;
    
    % 6x6 spatial mass matrix
    MassMatrix (6, 6) double = [ ...
      1.0 , 0.0 , 0.0 , 0.0 , 0.0 , 0.0 ; ...
      0.0 , 1.0 , 0.0 , 0.0 , 0.0 , 0.0 ; ...
      0.0 , 0.0 , 1.0 , 0.0 , 0.0 , 0.0 ; ...
      0.0 , 0.0 , 0.0 , 1.0 , 0.0 , 0.0 ; ...
      0.0 , 0.0 , 0.0 , 0.0 , 1.0 , 0.0 ; ...
      0.0 , 0.0 , 0.0 , 0.0 , 0.0 , 1.0 ; ...
    ];
    
    % 3x3 moment of inertia
    MomentOfInertia (3, 3) double = [ ...
      1.0 , 0.0 , 0.0 ; ...
      0.0 , 1.0 , 0.0 ; ...
      0.0 , 0.0 , 1.0 ; ...
    ];
    
  end
  
    
  
  %% CONSTRUCTOR
  methods
    
    function obj = RigidBody(varargin)
      %% RIGIDBODY
      
      
      
      % RIGIDBODY()
      % RIGIDBODY(Name, Value, ...)
      narginchk(0, Inf);
      
      % OBJ = RIGIDBODY(___)
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.body.RigidBody.parse( ...
          robotics.body.RigidBody.inputParser() ...
        , varargin{:} ....
      );
      
      obj@robotics.body.Body(pargs);
      
      % Fill in missing values
      if isempty(args.MomentOfInertia)
        args.MomentOfInertia = args.Mass * args.Geometry.InertiaTensor;
      end
      if isempty(args.MassMatrix)
        args.MassMatrix = blkdiag(args.MomentOfInertia, args.Mass * eye(3, 3));
      end
      
      % Assign values
      obj.ExternalForce   = args.ExternalForce;
      obj.Geometry        = args.Geometry;
      obj.Mass            = args.Mass;
      obj.MassMatrix      = args.MassMatrix;
      obj.MomentOfInertia = args.MomentOfInertia;
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = massless(varargin)
      %% MASSLESS
      
      
      
      obj = robotics.body.RigidBody( ...
          'Mass', 0 ...
        , 'MomentOfInertia', zeros(3, 3) ...
        , varargin{:} ...
      );
      
    end
    
    
    function obj = unitcuboid(varargin)
      %% UNITCUBOID
      
      
      
      obj = robotics.body.RigidBody( ...
          'Mass', 1.0 ...
        , 'Geometry', geometry.Cuboid.cube(1.0) ...
        , varargin{:} ...
      );
      
    end
    
  end
  
  
  
  %% PROTECTED METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      addParameter(ip, 'ExternalForce', robotics.force.Gravity());
      addParameter(ip, 'Geometry', geometry.Cuboid.cube(1));
      addParameter(ip, 'Mass', 1.0);
      addParameter(ip, 'MassMatrix', []);
      addParameter(ip, 'MomentOfInertia', []);
      
      ip.FunctionName    = 'robotics.body.RigidBody';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
