classdef RigidBody < cosseroots.body.Body
  %% RIGIDBODY
  %
  % RIGIDBODY(Name, Value, ...)
  %
  % Name/value pairs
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
    
    % Geometry object
    Geometry geometry.SpatialGeometry
    
    % Scalar mass
    Mass (1, 1) double = 1
    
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
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, vargs, nargs] = cosseroots.body.RigidBody.parse( ...
          cosseroots.body.RigidBody.inputParser() ...
        , varargin{:} ....
      );
      
      obj@cosseroots.body.Body(vargs);
      
      obj.Mass = args.Mass;
      obj.Geometry = args.Geometry;
      
      % Fill in missing values
      if isempty(args.MomentOfInertia)
        args.MomentOfInertia = obj.Mass * obj.Geometry.InertiaTensor;
      end
      obj.MomentOfInertia = args.MomentOfInertia;
      
      if isempty(args.MassMatrix)
        args.MassMatrix = blkdiag(obj.MomentOfInertia, obj.Mass * eye(3, 3));
      end
      obj.MassMatrix      = args.MassMatrix;
      
    end
    
  end
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = massless(varargin)
      %% MASSLESS
      
      
      
      obj = cosseroots.body.RigidBody( ...
          'Mass', 0.0 ...
        , 'Geometry', geometry.Cuboid.cube(0.0) ...
        , varargin{:} ...
      );
      
    end
    
    
    function obj = unitcuboid(varargin)
      %% UNITCUBOID
      
      
      
      obj = cosseroots.body.RigidBody( ...
          'Mass', 1.0 ...
        , 'Geometry', geometry.Cuboid.cube(1.0) ...
        , varargin{:} ...
      );
      
    end
    
  end
  
  
  
  %% PROTECTED STATIC METHODS
  methods ( Static, Access = protected)
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      addParameter(ip, 'Mass', 1.0);
      addParameter(ip, 'Geometry', geometry.Cuboid.cube(1));
      addParameter(ip, 'MomentOfInertia', []);
      addParameter(ip, 'MassMatrix', []);
      
      ip.FunctionName    = 'cosseroots.body.RigidBody';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
    
end
