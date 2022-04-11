classdef Rod < cosseroots.body.Body
  %% ROD
  %
  % ROD(Name, Value, ...)
  %
  % Name/value input arguments
  %
  %   CrossSection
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
  %   COSSEROOTS.BODY.BODY
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetObservable , AbortSet )
    
    % Object representing the shape of the cross-section. Mostly just used in
    % visualization
    CrossSection %geometry.shape.PlanarShape
    
    % Rod density [ kg / m3 ]
    Density (1, 1) double = 1
    
    % Callback of distributed forces
    % F(ROD, S, G, ETA)
    DistributedForces %boyer.forces.DistributedForce
    
    % Indicator how the rod's kinematics should be solved
    KinematicsSolver (1,:) char {mustBeMember(KinematicsSolver, {'spectral', 'integral'})} = 'spectral'
    
    % Unstrained length of rod [ m ]
    Length (1, 1) double = 1
    
    % Shear modulus of rod [ Pa ]
    ShearModulus (1, 1) double = 1
    
    % Shape function object used to evaluate $\Phi$
    ShapeFunction %fem.ShapeFunction
    
    % Linear elastic modulus [ Pa ]
    YoungModulus (1, 1) double = 1
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent )
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Vector of allowed strains, inferred from OBJ.STRAINMODEL
    AllowedStrains double
    
    % Mapping matrix of all strains to allowed strains
    B logical
    
    % Mapping matrix of all strains to constrained strains
    BBar logical
    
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
    
    % Number of free strains, inferred from OBJ.ALLOWEDSTRAINS
    NS (1, 1) double
    % Number of generalized elastic coordinates
    NQe (1, 1) double
    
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
      
      % Parse variable input arguments
      [args, pargs] = cosseroots.body.Rod.parse(varargin{:});
      
      % Call parent constructor with the structure of unmatched arguments
      obj@cosseroots.body.Body(pargs);
      
      % Short-hand variables for results
      sm  = args.StrainModel;
      L   = args.Length;
      rho = args.Density;
      E   = args.YoungModulus;
      G   = args.ShearModulus;
      cs  = args.CrossSection;
      sf  = args.ShapeFunction;
      df  = args.DistributedForces;
      
      % Set strain model and convert into logical vector form
      obj.StrainModel = sm;
      obj.AllowedStrains = cosseroots.model2allowedstrains(obj.StrainModel{:});
      
      % Strain decomposition matrices
      [obj.B, obj.BBar] = cosseroots.strain_decomposition(obj.AllowedStrains);
      
      % Cross-section of beam
      obj.CrossSection = cs;
      
      % Length of beam
      obj.Length = L;
      % Elastic modulus of beam
      obj.YoungModulus = E;
      % Shear modulus of beam
      obj.ShearModulus = G;
      % Density of rod
      obj.Density = rho;
      
      % Cross sectional area of beam
      obj.CrossSectionArea = area(cs);
      % Second moment of area of rods
      pmi = polar_moment_of_inertia(cs);
      ami = area_moment_of_inertia(cs);
      obj.MomentOfInertia = blkdiag(pmi, ami);
      
      % Shape function basis object
      obj.ShapeFunction = sf;
      
      
      % Number of strains
      obj.NS = sum(obj.AllowedStrains);
      % Number of generalized coordinates
      obj.NQe = obj.ShapeFunction.Order * obj.NS;
      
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
      obj.DistributedForces = df;
      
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
      
      
      
      r = cosseroots.body.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'CrossSection', geometry.shape.Ellipse.circle(0.0176) ...
        , 'Density', 7800 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 10 ...
        , 'ShearMdulus', 4.1 * 1e7 ...
        , 'YoungModulus', 2.1 * 1e11 ...
        , varargin{:} ...
      );
      
    end
    
    
    function r = boyerprimault(varargin)
      %% BOYERPRIMAULT
      
      
      
      r = cosseroots.body.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'CrossSection', geometry.shape.Ellipse.circle(0.01) ...
        , 'Density', 7800 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 10 ...
        , 'HookeanMatrix', diag([ 79 , 103 , 103 , 1.64 * 1e7 , 6.34 * 1e6, 6.34 * 1e6 ]) ...
        , varargin{:} ...
      );
      
    end
    
    
    function r = poolnoodle(varargin)
      %% POOLNOODLE
      
      
      
      r = cosseroots.body.Rod( ...
          'StrainModel', {'inextensible', 'kirchhoff'} ...
        , 'CrossSection', geometry.shape.Ellipse.circle(0.07) ...
        , 'Density', 950 ...
        , 'GravityConstant', 0 ...
        , 'GravityDirection', [ 0.0 ; 0.0 ; -1.0 ] ...
        , 'Length', 1.60 ...
        ... % No shear modulus readily available, so calculate from young's
        ... % modulus and poisson ratio
        , 'ShearModulus', shearmodulus(0.001 * 1e9, 1 / 4) ...
        , 'YoungModulus', 0.001 * 1e9 ... % 1 MPa
        , varargin{:} ...
      );
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      
      so = struct();
      so.CrossSection               = struct(obj.CrossSection);
      so.Density                    = obj.Density;
      so.DistributedForces          = func2str(obj.DistributedForces);
      so.KinematicsSolver           = obj.KinematicsSolver;
      so.Length                     = obj.Length;
      so.ShearModulus               = obj.ShearModulus;
      so.ShapeFunction              = struct(obj.ShapeFunction);
      so.YoungModulus               = obj.YoungModulus;
      so.AllowedStrains             = obj.AllowedStrains;
      so.DampingMatrix              = obj.DampingMatrix;
      so.GeneralizedDampingMatrix   = obj.GeneralizedDampingMatrix;
      so.GeneralizedStiffnessMatrix = obj.GeneralizedStiffnessMatrix;
      so.HookeanMatrix              = obj.HookeanMatrix;
      so.MassMatrix                 = obj.MassMatrix;
      so.MomentOfInertia            = obj.MomentOfInertia;
      so.NS                         = obj.NS;
      so.NQe                        = obj.NQe;
      so.ReducedDampingMatrix       = obj.ReducedDampingMatrix;
      so.ReducedMassMatrix          = obj.ReducedMassMatrix;
      so.ReducedHookeanMatrix       = obj.ReducedHookeanMatrix;
      so.ReferenceStrain            = obj.ReferenceStrain;
      so.ReferenceStrainAllowed     = obj.ReferenceStrainAllowed;
      so.ReferenceStrainConstrained = obj.ReferenceStrainConstrained;
      so.StrainModel                = obj.StrainModel;
      
      s = mergestructs(so, struct@cosseroots.body.Body(obj));
      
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
    
    function [args, pargs] = parse(varargin)
      %% PARSE
      
      
      
      ip = cosseroots.body.Rod.inputParser();
      parse(ip, varargin{:});
      
      args = ip.Results;
      pargs = ip.Unmatched;
      
    end
    
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      persistent ip_
      
      if isempty(ip_)
        ip_ = inputParser();
        
        addParameter(ip_, 'CrossSection', geometry.shape.Ellipse.circle(1e-3));
        addParameter(ip_, 'Density', 1000);
        addParameter(ip_, 'DistributedForces', @cosseroots.forces.void);
        addParameter(ip_, 'HookeanMatrix', []);
        addParameter(ip_, 'Length', 1);
        addParameter(ip_, 'KinematicsSolver', 'spectral');
        addParameter(ip_, 'MassMatrix', []);
        addParameter(ip_, 'ShapeFunction', fem.LegendrePolynomial(2));
        addParameter(ip_, 'ShearModulus', 1e6);
        addParameter(ip_, 'StrainModel', {'inextensible', 'kirchhoff'});
        addParameter(ip_, 'YoungModulus', 1e9);
        
        ip_.KeepUnmatched = true;
        ip_.FunctionName = 'cosseroots.body.Rod';
        
      end
      
      ip = ip_;
      
    end
    
  end
  
  
  
  %% OVERRIDEN PROTECTED METHODS
  methods ( Access = protected )
    
    function cobj = copyElement(obj)
      %% COPYELEMENT
      
      
      
      cobj = copyElement@cosseroots.body.Body(obj);
      
    end
    
  end
  
end
