classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) RigidBody < robotics.body.Body ...
    & matlab.mixin.Drawable
  %% RIGIDBODY
  % 
  %   ExternalForce
  % 
  %   MassMatrix
  % 
  %   MomentOfInertia
  % 
  %   SpatialInertiaMatrix
  %
  %   VisualShape
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties
    
    % Function handle to evaluate external forces
    ExternalForce (1, 1)
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Visual shape object
    VisualShape (1, 1)
    
    % Spatial inertia matrix
    SpatialInertiaMatrix (6, 6) double
    
  end
  
  
  
  %% DEPENDENT PROPERTIES
  properties ( Hidden , Dependent , SetAccess = protected )
    
    % Linear mass
    Mass (1, 1) double
    
    % Linear mass matrix
    MassMatrix (3, 3) double
    
    % Rotation moment of inertia matrix
    MomentOfInertia (3, 3) double
    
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
      
      % Construct object
      obj@robotics.body.Body();
      obj@matlab.mixin.Drawable();
      
      % Set defaults
      set( ...
          obj ...
        , 'ExternalForce'         , robotics.force.Void() ...
        , 'VisualShape'           , visualization.shape.PointMass() ...
        , 'SpatialInertiaMatrix'  , eye(6, 6) ...
      );
      
      % Set user-defined properties
      if nargin > 0 
        set(obj, varargin{:});
      end
    
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = massless(varargin)
      %% MASSLESS
      
      
      % Mass of body
      m = 0;
      
      obj = robotics.body.RigidBody( ...
          'VisualShape'         , visualization.shape.PointMass() ...
        , 'SpatialInertiaMatrix', blkdiag(m * eye(3, 3), m * eye(3, 3)) ...
        , varargin{:} ...
      );
      
    end
    
    
    function obj = unitcuboid(varargin)
      %% UNITCUBOID
      
      
      
      % Mass of body
      m = 1;
      % Side length of cube
      sl = 1.0;
      
      obj = robotics.body.RigidBody( ...
          'VisualShape'           , visualization.shape.Cuboid.cube(sl) ...
        , 'SpatialInertiaMatrix'  , blkdiag(m * inertiatensor(geometry.Cuboid.cube(sl)), m * eye(3, 3)) ...
        , varargin{:} ...
      );
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Mass(obj)
      %% MASS
      
      
      
      v = obj.SpatialInertiaMatrix(6,6);
      
    end
    
    
    function v = get.MassMatrix(obj)
      %% GET.MASSMATRIX
      
      
      
      v = obj.SpatialInertiaMatrix([4,5,6],[4,5,6]);
      
    end
    
    
    function v = get.MomentOfInertia(obj)
      %% GET.MOMENTOFINERTIA
      
      
      
      v = obj.SpatialInertiaMatrix([1,2,3],[1,2,3]);
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Default value for canvas
      hc = gobjects(1, 0);
      
      % If body has a visual shape defined
      if ~isempty(obj.VisualShape)
        % Create canvas for visual shape
        canvas(obj.VisualShape, ax, varargin{:});
        
        % Append canvas
        hc = [ hc , obj.VisualShape.Canvas ];
        
      end
      
      % If body has an external force
      if ~isempty(obj.ExternalForce)
        % Create canvas for external force
        canvas(obj.ExternalForce, ax, varargin{:});
        
        % Append canvas
        hc = [ hc , obj.ExternalForce.Canvas ];
        
      end
      
      % Set body's canvas to the visual shape's canvas
      obj.Canvas = hggroup();
      set(hc, 'Parent', obj.Canvas);
      
    end
    
    
    function drawImpl(obj, t, g, varargin)
      %% DRAWIMPL
      
      
      
      % Convert geometric transformation into position and rotation
      [R, p] = tform2cart(g);
      
      % If body has a visual shape defined
      if ~isempty(obj.VisualShape)
        % Draw visual shape
        draw(obj.VisualShape, p, R, varargin{:});
        
      end
      
      % If body has an external force
      if ~isempty(obj.ExternalForce)
        % Draw external force
        draw(obj.ExternalForce, obj, t, robotics.state.kinematics(g), varargin{:});
        
      end
      
    end
    
  end
  
end
