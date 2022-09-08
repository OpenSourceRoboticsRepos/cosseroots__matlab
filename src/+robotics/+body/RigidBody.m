classdef RigidBody < robotics.body.Body ...
    & viz.mixin.Drawable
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
      obj@viz.mixin.Drawable();
      
      % Set defaults
      vs = viz.body.PointMass();
      set( ...
          obj ...
        , 'ExternalForce'         , robotics.force.Void() ...
        , 'VisualShape'           , vs ...
        , 'SpatialInertiaMatrix'  , spatialinertiamatrix(vs, 1) ...
      );
      
      % Set user-defined properties
      if nargin > 0 
        set(obj, varargin{:});
      end
    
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
  
  
  
  %% SETTERS
  methods
    
    function set.ExternalForce(obj, v)
      %% EXTERNALFORCE
      
      
      if ~isempty(v)
        v.Parent = obj;
      end
      
      obj.ExternalForce = v;
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Access = protected )
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      % DRAW(BDY, T, G)
      n = 2;
      
    end
    
    
    function h = drawImpl(obj, ax, t, g)
      %% DRAWIMPL
      
      
      
      % Create a hg transform object to draw into
      h = hgtransform(ax);
      
      % Draw the visual shape
      hh = draw(obj.VisualShape, ax);
      
      % Link visual shape to the transformation object
      set(hh, 'Parent', h);
      
      % Translate visual shape to its position
      set(h, 'Matrix', tform2tmat(g));
      
    end
    
    
    function h = redrawImpl(obj, h, t, g)
      %% REDRAWIMPL
      
      
      
      % Translate visual shape to the center of the body
      set(h, 'Matrix', tform2tmat(g));
      
    end
    
    
    function styleImpl(obj, h, varargin)
      %% STYLEIMPL
      
      
      
      if nargin > 2
        style(obj.VisualShape, h.Children, varargin{:});
        
      end
      
    end
    
  end
  
end
