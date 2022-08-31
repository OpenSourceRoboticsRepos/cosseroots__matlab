classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Rod < robotics.joint.elastic.ElasticJoint
  %% ROD
  %
  % ROD(Name, Value, ...)
  %
  % Name/value input arguments
  %
  %   AllowedStrain
  %
  %   DampingMatrix
  %
  %   DistributedForces
  %
  %   HookeanMatrix
  %
  %   KinematicsSolver
  %
  %   Length
  %
  %   ShapeFunction
  %
  %   SpatialInertiaMatrix
  %
  %   ReferenceStrain
  %
  % See also
  %   ROBOTICS.JOINT.ELASTIC.ELASTICJOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Object representing the shape of the cross-section. Mostly just used in
    % visualization
    VisualShape (1, 1)
    
  end
  
  
  
  %% USER-DEFINED PROPERTIES
  properties ( SetAccess = protected )
    
    % Callback of distributed forces
    % F(ROD, S, G, ETA)
    DistributedForces (1, 1)
    
    % Indicator how the rod's kinematics should be solved
    KinematicsSolver (1, :) char {mustBeMember(KinematicsSolver, {'spectral', 'integral'})} = 'spectral'
    
  end
  
  
  
  %% USER-DEFINED READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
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
    ShapeFunction (1, 1)
    
    % 6x6 global mass matrix of system
    SpatialInertiaMatrix (6, 6) double
    
  end
  
  
  
  %% CALCULATED READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Mapping matrix of all strains to allowed strains
    B (6, :) double
    
    % Mapping matrix of all strains to constrained strains
    BBar (6, :) double
    
    % ExE matrix of generalized damping terms
    GeneralizedDampingMatrix (:, :) double
    
    % ExE matrix of generalized stiffness terms
    GeneralizedStiffnessMatrix (:, :) double
    
    % Number of free strains, inferred from OBJ.ALLOWEDSTRAIN
    NS (1, 1) double
    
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
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Dependent , Hidden )
    
    % Backwards compatability for elastic coordinates
    NQe
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Rod(varargin)
      %% ROD
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@robotics.joint.elastic.ElasticJoint();
      
      % Set defaults
      set( ...
          obj ...
        , 'AllowedStrain'       , [ 1 , 1 , 1 , 0 , 0 , 0 ] ...
        , 'Code'                , 'ER' ...
        , 'DampingMatrix'       , zeros(6, 6) ...
        , 'DistributedForces'   , cosseroots.force.distributed.Void() ...
        , 'VisualShape'         , visualization.shape.Ellipse.circle(0.1) ...
        , 'HookeanMatrix'       , eye(6, 6) ....
        , 'KinematicsSolver'    , 'spectral' ...
        , 'Length'              , 1.0 ...
        , 'ReferenceStrain'     , [ 0.0 , 0.0 , 0.0 , 1.0 , 0.0 , 0.0 ] ....
        , 'ShapeFunction'       , fem.LegendrePolynomial(2) ...
        , 'SpatialInertiaMatrix', eye(6, 6) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
      % And ensure the joint code is an *E*lastic *R*od
      set(obj, 'Code', 'ER');
      
      % Strain decomposition matrices
      [B_, BBar_] = cosseroots.strain_decomposition(obj.AllowedStrain);
      obj.B    = B_;
      obj.BBar = BBar_;
      
      % Some local variables for quicker calculation
      Bt_ = transpose(B_);
      BBart_ = transpose(BBar_);
      
      % Matrices of allowed/reduced beam dynamics
      obj.ReducedDampingMatrix        = Bt_ * obj.DampingMatrix         * B_;
      obj.ReducedHookeanMatrix        = Bt_ * obj.HookeanMatrix         * B_;
      obj.ReducedSpatialInertiaMatrix = Bt_ * obj.SpatialInertiaMatrix  * B_;
      
      % Reference strain of constrained strains and of free strains
      obj.ReferenceStrainConstrained = BBart_ * obj.ReferenceStrain;
      obj.ReferenceStrainAllowed     = Bt_    * obj.ReferenceStrain;
      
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
      
      % Generalized stiffness and damping matrix for elastic coordinates
      obj.GeneralizedDampingMatrix   = cosseroots.generalized_damping(  obj, 'ode');
      obj.GeneralizedStiffnessMatrix = cosseroots.generalized_stiffness(obj, 'ode');
      
    end
    
  end
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    function obj = sample1(varargin)
      %% SAMPLE1
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = model2allowedstrains('inextensible', 'kirchhoff');
      
      % Geometric properties
      Length = 10.0;
      Radius = 0.0176;
      Geometry = geometry.Ellipse.circle(Radius);
      VisualShape = visualization.shape.Ellipse.circle(Radius);
      CrossSectionArea = area(Geometry);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(Geometry);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Mechanical properties
      YoungsModulus = 2.1 * 1e11;
      ShearModulus  = 4.1 * 1e7;
      
      % Inertial properties
      Density = 7800;
      HookeanMatrix = blkdiag( ...
          diag([ ShearModulus  , YoungsModulus , YoungsModulus ]) .* MomentOfArea ...
        , diag([ YoungsModulus , ShearModulus  , ShearModulus  ]) .* CrossSectionArea ...
      );
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj = cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
         , 'DampingMatrix'        , DampingMatrix ...
         , 'VisualShape'          , VisualShape ...
         , 'HookeanMatrix'        , HookeanMatrix ...
         , 'Length'               , Length ...
         , 'ShapeFunction'        , ShapeFunction ...
         , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
         , varargin{:} ...
      );
      
    end
    
    
    function obj = boyerprimault(varargin)
      %% BOYERPRIMAULT
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = model2allowedstrains('inextensible', 'kirchhoff');
      
      % Geometric properties
      Length = 10.0;
      Radius = 0.01;
      Geometry = geometry.Ellipse.circle(Radius);
      VisualShape = visualization.shape.Ellipse.circle(Radius);
      CrossSectionArea = area(Geometry);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(Geometry);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Inertial properties
      Density = 7800;
      HookeanMatrix = [ 79 , 103 , 103 , 1.64 * 1e7 , 6.34 * 1e6, 6.34 * 1e6 ];
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj = cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
         , 'DampingMatrix'        , DampingMatrix ...
         , 'VisualShape'          , VisualShape ...
         , 'HookeanMatrix'        , HookeanMatrix ...
         , 'Length'               , Length ...
         , 'ShapeFunction'        , ShapeFunction ...
         , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
         , varargin{:} ...
      );
      
    end
    
    
    function obj = poolnoodle(varargin)
      %% POOLNOODLE
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = cosseroots.model2allowedstrains('inextensible', 'kirchhoff');
      
      % Geometric properties
      Length = 1.60;
      Radius = 0.07;
      Geometry = geometry.Ellipse.circle(Radius);
      VisualShape = visualization.shape.Ellipse.circle(Radius);
      CrossSectionArea = area(Geometry);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(Geometry);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Mechanical properties
      YoungsModulus = 0.001 * 1e9;
      ShearModulus  = shearmodulus(YoungsModulus, 1 / 4);
      
      % Inertial properties
      Density = 950;
      HookeanMatrix = blkdiag( ...
          diag([ ShearModulus  , YoungsModulus , YoungsModulus ]) .* MomentOfArea ...
        , diag([ YoungsModulus , ShearModulus  , ShearModulus  ]) .* CrossSectionArea ...
      );
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj = cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
         , 'DampingMatrix'        , DampingMatrix ...
         , 'VisualShape'          , VisualShape ...
         , 'HookeanMatrix'        , HookeanMatrix ...
         , 'Length'               , Length ...
         , 'ShapeFunction'        , ShapeFunction ...
         , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
         , varargin{:} ...
      );
      
    end
    
    
    function obj = gotelli(varargin)
      %% GOTELLI
      
      
      
      % General properties
      ShapeFunction = fem.LegendrePolynomial(2);
      AllowedStrain = [ 0 , 1 , 0 , 0 , 0 , 0 ];
      
      % Geometric properties
      Length = 1.00;
      Radius = 0.001;
      Geometry = geometry.Ellipse.circle(Radius);
      VisualShape = visualization.shape.Ellipse.circle(Radius);
      CrossSectionArea = area(Geometry);
      [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(Geometry);
      MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
      
      % Mechanical properties
      YoungsModulus = 21 * 1e4 * 1e6;
      ShearModulus  =  1       * 1e6;
      
      % Inertial properties
      Density = 7800;
      HookeanMatrix = blkdiag( ...
          diag([ ShearModulus  , YoungsModulus , YoungsModulus ]) .* MomentOfArea ...
        , diag([ YoungsModulus , ShearModulus  , ShearModulus  ]) .* CrossSectionArea ...
      );
      DampingMatrix = zeros(6, 6);
      SpatialInertiaMatrix = blkdiag( ...
          Density .* MomentOfArea ...
        , Density .* CrossSectionArea .* eye(3, 3) ...
      );
      
      % Construct object
      obj = cosseroots.joint.elastic.Rod( ...
          'AllowedStrain'         , AllowedStrain ...
         , 'DampingMatrix'        , DampingMatrix ...
         , 'VisualShape'          , VisualShape ...
         , 'HookeanMatrix'        , HookeanMatrix ...
         , 'Length'               , Length ...
         , 'ShapeFunction'        , ShapeFunction ...
         , 'SpatialInertiaMatrix' , SpatialInertiaMatrix ...
         , varargin{:} ...
      );
      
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
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      obj.Canvas = surf( ...
          ax ...
        , NaN(2, 2) ...
        , 'Tag', 'Surface' ...
        , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
      );
    
    end
    
    
    function drawImpl(obj, t, g, q, varargin)
      %% DRAWIMPL
      
      
      
      % Reconstruct shape
      ns = 7;
      rspan = linspace(0.0, 1.0, ns);
      x = robotics.state.kinematics( ...
          cosseroots.kinematics.reconstruction( ...
              obj ...
            , 0.0 ...
            , robotics.state.kinematics(g) ...
            , robotics.state.joint(q) ...
            , rspan ...
          ) ...
        );
      
      % Get directors and positions
      [R, p] = tform2cart(x.g);
      % Swept surface is in the XY plane but we must move it into the YZ plane.
      % Thus, we will pre-transform every orientation by roty(-pi/2) before
      % sweeping the surface
      Rxy = [ ...
         0 ,  0 , -1  ; ...
         0 , +1 ,  0 ; ...
        +1 ,  0 ,  0 ; ...
      ];
      R = pagemult(R, Rxy);
      
      % Sweep visual shape along path
      XYZ = sweep3(obj.VisualShape, p, R);
      
      % Set coordinates of the joint's surface
      set( ...
          obj.Canvas ...
        , 'XData', XYZ(:,:,1) ...
        , 'YData', XYZ(:,:,2) ...
        , 'ZData', XYZ(:,:,3) ...
      );
      
    end
    
  end
  
end
