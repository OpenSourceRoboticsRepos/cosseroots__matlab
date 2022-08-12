classdef Rod < robotics.joint.elastic.ElasticJoint
  %% ROD
  %
  % ROD(Name, Value, ...)
  %
  % Name/value input arguments
  %
  %   Geometry
  %
  %   Density
  %
  %   Length
  %
  %   ShapeFunction
  %
  %   ShearModulus
  % 
  %   StrainModel
  %
  %   YoungModulus
  %
  % See also
  %   ROBOTICS.JOINT.ELASTIC.ELASTICJOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetObservable , AbortSet )
    
    % Object representing the shape of the cross-section. Mostly just used in
    % visualization
    Geometry (1, 1) geometry.PlanarGeometry
    
    % Rod density [ kg / m3 ]
    Density (1, 1) double = 1
    
    % Callback of distributed forces
    % F(ROD, S, G, ETA)
    DistributedForces (1, 1) cosseroots.force.distributed.DistributedForce = cosseroots.force.distributed.Void()
    
    % Indicator how the rod's kinematics should be solved
    KinematicsSolver (1, :) char {mustBeMember(KinematicsSolver, {'spectral', 'integral'})} = 'spectral'
    
    % Unstrained length of rod [ m ]
    Length (1, 1) double = 1
    
    % Shear modulus of rod [ Pa ]
    ShearModulus (1, 1) double = 1
    
    % Shape function object used to evaluate $\Phi$
    ShapeFunction fem.ShapeFunction
    
    % Linear elastic modulus [ Pa ]
    YoungModulus (1, 1) double = 1
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Backwards compatability for elastic coordinates
    NQe
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Vector of allowed strains, inferred from OBJ.STRAINMODEL
    AllowedStrain (1, 6) double
    
    % Mapping matrix of all strains to allowed strains
    B (6, :) double
    
    % Mapping matrix of all strains to constrained strains
    BBar (6, :) double
    
    % Rod's cross section area [ m2 ]
    CrossSectionArea (1, 1) double
    
    % 6x6 global damping matrix
    DampingMatrix (6, 6) double = zeros(6, 6)
    
    % ExE matrix of generalized damping terms
    GeneralizedDampingMatrix (:, :) double
    
    % ExE matrix of generalized stiffness terms
    GeneralizedStiffnessMatrix (:, :) double
    
    % 6x6 Hookean matrix of block((3x3) , (3x3)) angular and linear hookean
    % matrices
    HookeanMatrix (6, 6) double = zeros(6, 6)
    
    % 6x6 global mass matrix of system
    MassMatrix (6, 6) double = zeros(6, 6)
    
    % 3x3 Moment of inertia as diag(POLAR, AREA(1), AREA(2))
    MomentOfInertia (3, 3) double = zeros(3, 3)
    
    % Number of free strains, inferred from OBJ.ALLOWEDSTRAIN
    NS (1, 1) double
    
    % SxS damping matrix
    ReducedDampingMatrix (:, :) double
    
    % SxS mass matrix
    ReducedMassMatrix (:, :) double
    
    % SxS hookean matrix
    ReducedHookeanMatrix (:, :) double
    
    % 6x1 vector of full reference strains
    ReferenceStrain (6, 1) double = [ 0.0 ; 0.0 ; 0.0 ; 1.0 ; 0.0 ; 0.0 ];
    
    % Sx1 vector of reference strains of allowed strains  ( B^T * xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainAllowed (:, 1) double
    
    % (6-S)x1 vector of reference strains of constrained strains ( BBar^T *
    % xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainConstrained (:, 1) double
    
    % Human readable name of strain model
    StrainModel cell{char}
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Rod(varargin)
      %% ROD
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = cosseroots.joint.elastic.Rod.parse( ...
          cosseroots.joint.elastic.Rod.inputParser() ...
        , varargin{:} ....
      );
      
      % Set additional properties of the parents' constructors
      pargs.Code = 'Rod';
      
      % Call parent constructor with the structure of unmatched arguments
      obj@robotics.joint.elastic.ElasticJoint(pargs);
      
      % Set strain model and convert into logical vector form
      obj.StrainModel = args.StrainModel;
      if  isempty(args.AllowedStrain)
        args.AllowedStrain = cosseroots.model2allowedstrains(obj.StrainModel{:});
      end
      obj.AllowedStrain = args.AllowedStrain;
      
      % Strain decomposition matrices
      [obj.B, obj.BBar] = cosseroots.strain_decomposition(obj.AllowedStrain);
      
      % Cross-section of beam
      obj.Geometry = args.Geometry;
      
      % Length of beam
      obj.Length = args.Length;
      % Elastic modulus of beam
      obj.YoungModulus = args.YoungModulus;
      E = obj.YoungModulus;
      % Shear modulus of beam
      obj.ShearModulus = args.ShearModulus;
      G = obj.ShearModulus;
      % Density of rod
      obj.Density = args.Density;
      
      % Cross sectional area of beam
      if isempty(args.CrossSectionArea)
        args.CrossSectionArea = area(obj.Geometry);
      end
      obj.CrossSectionArea = args.CrossSectionArea;
      
      % Second moment of area of rods
      if isempty(args.MomentOfInertia)
        args.MomentOfInertia = blkdiag( ...
            obj.Geometry.PolarSecondMomentOfArea ...
          , obj.Geometry.PlanarSecondMomentOfArea ...
        );
      end
      obj.MomentOfInertia = args.MomentOfInertia;
      
      % Shape function basis object
      obj.ShapeFunction = args.ShapeFunction;
      
      % Number of strains
      obj.NS = sum(obj.AllowedStrain);
      % Number of generalized coordinates
      obj.NQ     = obj.ShapeFunction.DegreesOfFreedom * obj.NS;
      obj.NQdot  = obj.NQ;
      obj.NQddot = obj.NQdot;
      obj.Q0 = robotics.state.joint( ...
          zeros(obj.NQ, 1) ...
        , zeros(obj.NQdot, 1) ...
        , zeros(obj.NQddot, 1) ...
      );
      
      % Full spatial damping matrix
      obj.DampingMatrix = diag(zeros(6, 1));
      % Full spatial hookean matrix
      if isempty(args.HookeanMatrix)
        args.HookeanMatrix = blkdiag( ...
            diag([G, E, E]) .* obj.MomentOfInertia ...
          , diag([E, G, G]) .* obj.CrossSectionArea ...
        );
      end
      obj.HookeanMatrix = args.HookeanMatrix;
      % Full spatial mass matrix
      if isempty(args.MassMatrix)
        args.MassMatrix = blkdiag( ...
              obj.Density .* obj.MomentOfInertia ...
            , obj.Density .* obj.CrossSectionArea .* eye(3, 3) ...
        );
      end
      obj.MassMatrix = args.MassMatrix;
      
      % Matrices of allowed/reduced beam dynamics
      obj.ReducedDampingMatrix = transpose(obj.B) * obj.DampingMatrix * obj.B;
      obj.ReducedHookeanMatrix = transpose(obj.B) * obj.HookeanMatrix * obj.B;
      obj.ReducedMassMatrix    = transpose(obj.B) * obj.MassMatrix    * obj.B;
      
      % % Generalized stiffness and damping matrix for elastic coordinates
      obj.GeneralizedDampingMatrix   = cosseroots.generalized_damping(obj, 'ode');
      obj.GeneralizedStiffnessMatrix = cosseroots.generalized_stiffness(obj, 'ode');
      
      % State-dependent external wrench in local rod frame
      obj.DistributedForces = args.DistributedForces;
      
      % Reference strain configuration
      obj.ReferenceStrain = [ 0.0 ; 0.0 ; 0.0 ; 1.0 ; 0.0 ; 0.0 ];
      % Reference strain of constrained strains
      obj.ReferenceStrainConstrained = transpose(obj.BBar) * obj.ReferenceStrain;
      % Reference strain of free strains
      obj.ReferenceStrainAllowed     = transpose(obj.B)    * obj.ReferenceStrain;
      
      % Kinematics solver: spectral or integral
      obj.KinematicsSolver = args.KinematicsSolver;
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function r = sample1(varargin)
      %% ROD1
      
      
      
      r = cosseroots.joint.elastic.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'Geometry', geometry.Ellipse.circle(0.0176) ...
        , 'Density', 7800 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 10 ...
        , 'ShearMdulus', 4.1 * 1e7 ...
        , 'YoungModulus', 2.1 * 1e11 ...
        , varargin{:} ...
      );
      
    end
    
    
    function r = boyerprimault(varargin)
      %% BOYERPRIMAULT
      
      
      
      r = cosseroots.joint.elastic.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'Geometry', geometry.Ellipse.circle(0.01) ...
        , 'Density', 7800 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 10 ...
        , 'HookeanMatrix', diag([ 79 , 103 , 103 , 1.64 * 1e7 , 6.34 * 1e6, 6.34 * 1e6 ]) ...
        , varargin{:} ...
      );
      
    end
    
    
    function r = poolnoodle(varargin)
      %% POOLNOODLE
      
      
      
      r = cosseroots.joint.elastic.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'Geometry', geometry.Ellipse.circle(0.07) ...
        , 'Density', 950 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 1.60 ...
        ... % No shear modulus readily available, so calculate from young's
        ... % modulus and poisson ratio
        , 'ShearModulus', shearmodulus(0.001 * 1e9, 1 / 4) ...
        , 'YoungModulus', 0.001 * 1e9 ... % 1 MPa
        , varargin{:} ...
      );
      
    end
    
    
    function r = gotelli(varargin)
      %% GOTELLI
      
      
      
      r = cosseroots.joint.elastic.Rod( ...
          'AllowedStrain', [ 0 , 1 , 0 , 0 , 0 , 0 ] ...
        , 'Geometry', geometry.Ellipse.circle(1e-3) ...
        , 'Density', 7800 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 1.00 ...
        ... % No shear modulus readily available, so calculate from young's
        ... % modulus and poisson ratio
        , 'ShearModulus', 1 * 1e6 ...
        , 'YoungModulus', 21 * 1e4 * 1e6 ... % 1 MPa
        , varargin{:} ...
      );
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      
      so = struct();
      so.Geometry                   = struct(obj.Geometry);
      so.Density                    = obj.Density;
      so.DistributedForces          = class(obj.DistributedForces);
      so.KinematicsSolver           = obj.KinematicsSolver;
      so.Length                     = obj.Length;
      so.ShearModulus               = obj.ShearModulus;
      so.ShapeFunction              = struct(obj.ShapeFunction);
      so.YoungModulus               = obj.YoungModulus;
      so.AllowedStrain              = obj.AllowedStrain;
      so.DampingMatrix              = obj.DampingMatrix;
      so.GeneralizedDampingMatrix   = obj.GeneralizedDampingMatrix;
      so.GeneralizedStiffnessMatrix = obj.GeneralizedStiffnessMatrix;
      so.HookeanMatrix              = obj.HookeanMatrix;
      so.MassMatrix                 = obj.MassMatrix;
      so.MomentOfInertia            = obj.MomentOfInertia;
      so.NS                         = obj.NS;
      so.NQ                         = obj.NQ;
      so.ReducedDampingMatrix       = obj.ReducedDampingMatrix;
      so.ReducedMassMatrix          = obj.ReducedMassMatrix;
      so.ReducedHookeanMatrix       = obj.ReducedHookeanMatrix;
      so.ReferenceStrain            = obj.ReferenceStrain;
      so.ReferenceStrainAllowed     = obj.ReferenceStrainAllowed;
      so.ReferenceStrainConstrained = obj.ReferenceStrainConstrained;
      so.StrainModel                = obj.StrainModel;
      
      s = mergestructs(so, struct@robotics.joint.elastic.ElasticJoint(obj));
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NQe(obj)
      %% GET.NQE
      
      
      
      v = obj.NQ;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.KinematicsSolver(obj, v)
      %% SET.KINEMATICSSOLVER
      
      
      
      obj.KinematicsSolver = lower(v);
      
    end
    
  end
  
  
  
  %% PROTECTED STATIC METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();

      addParameter(ip, 'Geometry', geometry.Ellipse.circle(0.10));
      addParameter(ip, 'CrossSectionArea', []);
      addParameter(ip, 'Density', 1000);
      addParameter(ip, 'DistributedForces', cosseroots.force.distributed.Void());
      addParameter(ip, 'HookeanMatrix', []);
      addParameter(ip, 'Length', 1);
      addParameter(ip, 'KinematicsSolver', 'spectral');
      addParameter(ip, 'MassMatrix', []);
      addParameter(ip, 'MomentOfInertia', []);
      addParameter(ip, 'ShapeFunction', fem.LegendrePolynomial(2));
      addParameter(ip, 'ShearModulus', 1e6);
      addParameter(ip, 'StrainModel', {'inextensible', 'kirchhoff'});
      addParameter(ip, 'YoungModulus', 1e9);
      addParameter(ip, 'AllowedStrain', []);
      
      ip.FunctionName    = 'cosseroots.joint.elastic.Rod';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
  
  
  %% OVERRIDEN PROTECTED METHODS
  methods ( Access = protected )
    
    function cobj = copyElement(obj)
      %% COPYELEMENT
      
      
      
      cobj = copyElement@robotics.joint.elastic.ElasticJoint(obj);
      
    end
    
  end
  
end
