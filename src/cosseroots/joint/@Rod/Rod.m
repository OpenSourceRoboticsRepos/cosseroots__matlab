classdef Rod < ElasticJoint
  %% ROD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    SpectralIntegrationOptions struct = struct( ...
        'Nodes', 31 ...
    );
    
  end
  
  
  
  %% CONSTRUCTABLE PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % Vector of allowed strains, inferred from OBJ.STRAINMODEL
    AllowedStrain (1, 6) double
    
    % 6x6 global damping matrix
    DampingMatrix (6, 6) double
    
    % 6x6 Hookean matrix of block((3x3) , (3x3)) angular and linear hookean
    % matrices
    HookeanMatrix (6, 6) double
    
    % Unstrained length of rod [ m ]
    Length (1, 1) double
    
    % 6x1 vector of full reference strains
    ReferenceStrain (6, 1) double
    
    % Shape function object used to evaluate $\Phi$
    BasisFunction (1, 1)
    
  end
  
  
  
  %% CALCULTAED READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternlAccess} )
    
    % Mapping matrix of all strains to allowed strains
    B (6, :) double
    
    % Mapping matrix of all strains to constrained strains
    BBar (6, :) double
    
    % ExE matrix of generalized damping terms
    GeneralizedDampingMatrix (:, :) double
    
    % ExE matrix of generalized stiffness terms
    GeneralizedStiffnessMatrix (:, :) double
    
    % Number of free strains, inferred from OBJ.ALLOWEDSTRAIN
    StrainNumber (1, 1) double
    
    % SxS damping matrix
    ReducedDampingMatrix (:, :) double
    
    % SxS hookean matrix
    ReducedHookeanMatrix (:, :) double
    
    % SxS mass matrix
    ReducedSpatialInertiaMatrix (:, :) double
    
    % Sx1 vector of reference strains of allowed strains  ( B^T * xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainAllowed (:, 1) double
    
    % (6-S)x1 vector of reference strains of constrained strains ( BBar^T *
    % xi_ref)
    % @TODO Make this a callback of path coordinate (X)
    ReferenceStrainConstrained (:, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    SpectralNodes (1,:) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Rod(varargin)
      %% ROD
      
      
      
      obj@ElasticJoint();
      
      obj.AllowedStrain        = [ 1 , 1 , 1 , 0 , 0 , 0 ];
      obj.DampingMatrix        = zeros(6, 6);
%       obj.Visual                = viz.body.Circle('Radius', 0.1);
      obj.HookeanMatrix        = eye(6, 6);
      obj.Length               = 1.0;
      obj.ReferenceStrain      = [ 0.0 , 0.0 , 0.0 , 1.0 , 0.0 , 0.0 ];
      obj.BasisFunction        = LegendrePolynomial(2);
      obj.SpatialInertiaMatrix = eye(6, 6);
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.SpectralIntegrationOptions(obj, v)
      %% SET.SPECTRALINTEGRATIONOPTIONS
      
      
      
      if ~isempty(fieldnames(v))
        v = obj.SpectralIntegrationOptions * v;
      end
      
      obj.SpectralIntegrationOptions = v;
      
    end
    
    
    function set.BasisFunction(obj, v)
      %% SET.BASISFUNCTION
      
      
      
      validateattributes(v, {'PolynomialBasisFunction'}, {'nonempty'});
      
      obj.BasisFunction = v;
      
    end
    
  end
  
  
  
  %% MODEL METHODS
  methods ( Sealed )
    
    phi = shapefuns(obj, s)
      %% SHAPEFUNS
    
    
    [xi, xidot, xiddot] = strain(obj, s, q, qdot, qddot)
      %% STRAIN
    
    
    [vxi, vxidot, vxiddot] = tangentStrain(obj, s, vq, vqdot, vqddot)
      %% TANGENTSTRAIN
    
    
    Kee = generalizedStiffness(obj, mode, options)
      %% GENERALIZEDSTIFFNESS
    
    
    Dee = generalizedDamping(obj, mode, options)
      %% GENERALIZEDDAMPING
    
    
    [T, eta] = reconstruction(obj, xq, s)
      %% RECONSTRUCTION
    
  end
  
  
  
  %% PUBLIC STATIC METHODS
  methods ( Static , Sealed )
    
    [B, Bbar] = strainDecomposition(xia)
      %% STRAINDECOMPOSITION
    
  end
  
  
  
  %% FINAL KINEMATICS METHODS
  methods ( Sealed , Access = protected )
    
    T = tformImpl(obj, q)
      %% TFORMIMPL
    
    
    [T, eta] = reconstructionImpl(obj, xq, s)
      %% RECONSTRUCTIONIMPL
    
    
    [T, eta, etadot] = forwardRNEAImpl(obj, xq)
      %% FORWARDRNEAIMPL
    
    
    [F0, Qa] = backwardRNEAImpl(obj, x1, xq, F1)
      %% BACKWARDRNEAIMPL
    
    
    [vzeta, veta, vetadot] = tangentForwardRNEAImpl(obj, xq, vxq)
      %% TANGENTFORWARDRNEAIMPL
    
    
    [vF0, vQa] = tangentBackwardRNEAImpl(obj, x1, xq, F1, vx1, vxzq, vF1)
      %% TANGENTBACKWARDRNEAIMPL
      
      
  end
  
  
  
  %% INTERNAL CONCRETE METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Create nodes for spectral integration
      nn = obj.SpectralIntegrationOptions.Nodes;
      obj.SpectralNodes = flip(chebpts2(nn - 1, [ 0.0 , 1.0 ]), 2);
      
      % Strain decomposition matrices
      [obj.B, obj.BBar] = Rod.strainDecomposition(obj.AllowedStrain);
      
      % Some local variables for quicker calculation
      B_     = obj.B;
      BBar_  = obj.BBar;
      Bt_    = transpose(B_);
      BBart_ = transpose(BBar_);
      
      % Number of strains
      obj.StrainNumber = sum(obj.AllowedStrain);
      
      % Number of generalized coordinates
      obj.PositionNumber = obj.BasisFunction.DegreesOfFreedom * obj.StrainNumber;
      obj.VelocityNumber = obj.PositionNumber;
      
      % Home position and position limits
      obj.HomePosition = zeros(obj.PositionNumber, 1);
      obj.PositionLimits = [ -Inf(obj.PositionNumber, 1) , +Inf(obj.PositionNumber, 1) ];
      
      % Matrices of allowed/reduced beam dynamics
      obj.ReducedDampingMatrix        = reduceMatrix(obj, obj.DampingMatrix);
      obj.ReducedHookeanMatrix        = reduceMatrix(obj, obj.HookeanMatrix);
      obj.ReducedSpatialInertiaMatrix = reduceMatrix(obj, obj.SpatialInertiaMatrix);
      
      % Reference strain of constrained strains and of free strains
      obj.ReferenceStrainConstrained = BBart_ * obj.ReferenceStrain;
      obj.ReferenceStrainAllowed     = Bt_    * obj.ReferenceStrain;
      
      % Generalized stiffness and damping matrix for elastic coordinates
      obj.GeneralizedDampingMatrix   = generalizedMatrix(obj, obj.ReducedDampingMatrix, 'ode');
      obj.GeneralizedStiffnessMatrix = generalizedMatrix(obj, obj.ReducedHookeanMatrix, 'ode');
      
    end
    
    
    function hp = drawDeformationImpl(obj, ax, q, varargin)
      %% DRAWDEFORMATIONIMPL
      
      
      T = reconstruction(obj, {q});
      [~, p] = tform2cart(T);
      
      hp = plot3( ...
        ax ...
        , p(1,:), p(2,:), p(3,:) ...
        , 'LineStyle', '-' ...
        , 'Color', color('black') ...
        , 'Tag', 'Centerline' ...
      );
      
    end
    
    
    function redrawDeformationImpl(obj, h, q, varargin)
      %% REDRAWDEFORMATIONIMPL
      
      
      T = reconstruction(obj, {q});
      [~, p] = tform2cart(T);
      
      set( ...
        findobj(h, 'Tag', 'Centerline') ...
        , 'XData', p(1,:) ...
        , 'YData', p(2,:) ...
        , 'ZData', p(3,:) ...
      );
      
    end
    
    
    function Mr = reduceMatrix(obj, M)
      %% REDUCEMATRIX
      
      
      
      Mr = transpose(obj.B) * M * obj.B;
      
    end
    
    
    K = generalizedMatrix(obj, m, mode, options)
      %% GENERALIZEDMATRIX
    
  end
  
  
  
  %% INTERNAL ODE METHODS
  methods ( Access = protected )
    
    [A, b] = odeForwardRNEA(obj, s, k, d, p)
      %% ODEFORWARDRNEA
    
    
    
    [A, b] = odeBackwardRNEA(obj, s, k, d, p)
      %% ODEBACKWARDRNEA
    
    
    
    [A, b] = odeReconstruction(obj, s, k, d, p)
      %% ODERECONSTRUCTION
    
    
    
    [A, b] = odeTForm(obj, s, k, d, p)
      %% ODETFORM
    
    
    
    [A, b] = odeQ(obj, s, k, d, p)
      %% ODEQ
    
    
    
    [A, b] = odeR(obj, s, k, d, p)
      %% ODER
    
    
    
    [A, b] = odeEta(obj, s, k, d, p)
      %% ODEETA
    
    
    
    [A, b] = odeEtadot(obj, s, k, d, p)
      %% ODEETADOT
    
    
    
    [A, b] = odeLambda(obj, s, k, d, e, p)
      %% ODELAMBDA
    
    
    
    [A, b] = odeQa(obj, s, k, d, e, p)
      %% ODEQA
    
    
    
    [A, b] = odeTangentForwardRNEA(obj, s, k, d, vk, vd, p)
      %% ODETANGENTFORWARDRNEA
    
    
    
    [A, b] = odeTangentBackwardRNEA(obj, s, k, d, vk, vd, p)
      %% ODETANGENTBACKWARDRNEA
    
    
    
    [A, b] = odeTangentReconstruction(obj, s, k, d, vk, vd, p)
      %% ODETANGENTRECONSTRUCTION
    
    
    
    [A, b] = odeTangentZeta(obj, s, k, d, vk, vd, p)
      %% ODETANGENTZETA
    
    
    
    [A, b] = odeTangentEta(obj, s, k, d, vk, vd, p)
      %% ODETANGENTETA
    
    
    
    [A, b] = odeTangentEtadot(obj, s, k, d, vk, vd, p)
      %% ODETANGENTETADOT
    
    
    
    [A, b] = odeTangentLambda(obj, s, k, d, e, vk, vd, ve, p)
      %% ODETANGENTLAMBDA
    
    
    
    [A, b] = odeTangentQa(obj, s, k, d, e, vk, vd, ve, p)
      %% ODETANGENTQA
    
    
    
    function dkds = odeGeneralizedMatrix(obj, K, s)
      %% ODEGENERALIZEDMATRIX
      
      
      
      % Evaluate basis function
      phi = shapefuns(obj, s);
      
      % Integrand part in matrix form, then reshaped into column vector
      dkds = reshape(obj.Length * transpose(phi) * K * phi, [], 1);
      
    end
    
  end
  
end
