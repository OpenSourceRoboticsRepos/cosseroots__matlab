classdef Rod < boyer2021.body.Body
  %% ROD
  
  
  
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
    
    % Gravity vector [ ]
    Gravity (6, 1) double = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; -1.0 ];
    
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
    
    % NSxNS matrix of generalized damping terms
    GeneralizedDampingMatrix (:, :) double
    
    % NSxNS matrix of generalized stiffness terms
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
    
    % NSxNS damping matrix
    ReducedDampingMatrix (:, :) double
    
    % NSxNS mass matrix
    ReducedMassMatrix (:, :) double
    
    % NSxNS hookean matrix
    ReducedHookeanMatrix (:, :) double
    
    % 6x1 vector of full reference strains
    ReferenceStrain (6, 1) double = [ 0.0 ; 0.0 ; 0.0 ; 1.0 ; 0.0 ; 0.0 ];
    
    % NSx1 vector of reference strains of allowed strains  ( B^T * xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainAllowed (:, 1) double
    
    % (6-NS)x1 vector of reference strains of constrained strains ( BBar^T *
    % xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainConstrained (:, 1) double
    
    % Human readable name of strain model
    StrainModel cell{char}
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Rod(sm)
      %% ROD
      
      
      
      narginchk(1, Inf);
      nargoutchk(0, 1);
      
      obj@boyer2021.body.Body();
      
      % Set strain model and convert into logical vector form
      obj.StrainModel = sm;
      obj.AllowedStrains = boyer2021.model2allowedstrains(obj.StrainModel{:});
      
      % Strain decomposition matrices
      [obj.B, obj.BBar] = boyer2021.strain_decomposition(obj.AllowedStrains);
      
      % Gravitational constant
      g = 0.00;
      % Gravity vector
      obj.Gravity = g .* ( -boyer2021.delta(6, 6) );
      
      % Radius of beam
      Rb = 0.0176 / 2;
      % Cross-section of beam
      cs = geometry.shape.Ellipse(Rb, Rb);
      obj.CrossSection = cs;
      
      % Length of beam
      L = 10;
      obj.Length = L;
      % Elastic modulus of beam
      E = 2.1 * 1e11;
      obj.ElasticModulus = E;
      % Shear modulus of beam
      G = 4.1 * 1e7;
      obj.ShearModulus = G;
      % Density of rod
      rho = 7800;
      obj.Density = rho;
      
      % Cross sectional area of beam
      obj.CrossSectionArea = area(cs);
      % Second moment of area of rods
      pmi = polar_moment_of_inertia(cs);
      ami = area_moment_of_inertia(cs);
      obj.MomentOfInertia = blkdiag(pmi, ami);
      
      % Degree of polynomial basis
      d = 2;
      % Shape function basis object
      obj.ShapeFunction = fem.LegendrePolynomial(d);
      
      % Number of strains
      obj.NS = sum(obj.AllowedStrains);
      % Number of generalized coordinates
      obj.NQe = obj.ShapeFunction.Order * obj.NS;
      
      % Full spatial damping matrix
      obj.DampingMatrix = diag(zeros(6, 1));
      % Full spatial hookean matrix
      obj.HookeanMatrix = blkdiag( ...
          diag([G, E, E]) .* obj.MomentOfInertia ...
        , obj.CrossSectionArea .* diag([E, G, G]) ...
      );
      % Full spatial mass matrix
      obj.MassMatrix = blkdiag( ...
            obj.Density .* obj.MomentOfInertia ...
          , obj.Density * obj.CrossSectionArea .* eye(3, 3) ...
      );
%       obj.MassMatrix = diag([10, 20, 20, 1, 1, 1]);
%       obj.HookeanMatrix = diag([500, 500, 500, 1e4, 1e4, 1e4]);

      % Matrices of allowed/reduced beam dynamics
      obj.ReducedDampingMatrix = transpose(obj.B) * obj.DampingMatrix * obj.B;
      obj.ReducedHookeanMatrix = transpose(obj.B) * obj.HookeanMatrix * obj.B;
      obj.ReducedMassMatrix = transpose(obj.B) * obj.MassMatrix * obj.B;
      
      % % Generalized stiffness and damping matrix for elastic coordinates
      obj.GeneralizedDampingMatrix = boyer2021.generalized_damping(obj, 'ode');
      obj.GeneralizedStiffnessMatrix = boyer2021.generalized_stiffness(obj, 'ode');
      
      % State-dependent external wrench in local rod frame
      obj.DistributedForces = @boyer2021.forces.gravity;
      
      % Reference strain configuration
      obj.ReferenceStrain = [ 0.0 ; 0.0 ; 0.0 ; 1.0 ; 0.0 ; 0.0 ];
      % Reference strain of constrained strains
      obj.ReferenceStrainConstrained = transpose(obj.BBar) * obj.ReferenceStrain;
      % Reference strain of free strains
      obj.ReferenceStrainAllowed = transpose(obj.B) * obj.ReferenceStrain;
      
    end
    
  end
  
  
  
  %% EVENT CALLBACK METHODS
  methods ( Access = protected )
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
  end
  
end
