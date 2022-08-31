classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) CylindricalTube < visualization.shape.SpatialShape
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RADIUS, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Radius (1, 2) double
    
    Height (1, 1) double
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    InnerRadius (1, 1) double
    
    OuterRadius (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = CylindricalTube(rinner, router, h)
      %% CYLINDRICALTUBE
      
      
      
      % CYLINDRICALTUBE(RINNER, ROUTER, HEIGHT)
      narginchk(3, 3);
      
      % CYLINDRICALTUBE(___)
      % OBJ = CYLINDRICALTUBE(___)
      nargoutchk(0, 1);
      
      obj@visualization.shape.SpatialShape();
      
      set( ...
          obj ...
        , 'Radius', [rinner, router] ...
        , 'Height', h ...
        , 'NFaces', 23 ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.CylindricalTube(0.0 , 1.0, 1.0);
      
    end
    
    
    function obj = cylinder(radius, height)
      %% CYLINDER
      
      
      
      % CYLINDER()
      % CYLINDER(RADIUS)
      % CYLINDER(RADIUS, HEIGHT)
      narginchk(0, 2);
      
      % CYLINDER(___)
      % OBJ = CYLINDER(___)
      nargoutchk(0, 1);
      
      % CYLINDER()
      if nargin < 1 || isempty(radius)
        radius = 1.0;
      end
      
      % CYLINDER(RADIUS)
      if nargin < 2 || isempty(height)
        height = 1.0;
      end
      
      obj = visualization.shape.CylindricalTube(0.0 , radius, height);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.InnerRadius(obj)
      %% GET.INNERRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.OuterRadius(obj)
      %% GET.OUTERRADIUS
      
      
      
      v = obj.Radius(2);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Radius(obj, v)
      %% SET.RADIUS
      
      
      
      obj.Radius = sort(v);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      % Number of faces
      n = obj.NFaces;
      
      % Some general indices
      fn  = transpose(1:n);
      fnn = fn + n;
      
      % Make faces of outer surface
      fs = [ fn , circshift(fn, -1) , circshift(fnn, -1), fnn ];
      
      % Add inner surface if needed
      if obj.Radius(1) > 0
        fs = [ ...
          fs ; ...
          fs + 2 * n ; ...
        ];
      
      end
      
      % Bottom and top faces
      fb = 1:n;
      ft = fb + n;
      
      % Add inner hole to patch
      if obj.Radius(1) > 0
        fb = [ fb , fb(1) ];
        fb = [ fb , fb + 2 * n ];
        ft = fb + n;
        
      end
      
      % Ensure all faces have the same dimensions
      if n < 4
        fb = padarray(fb, [0, 4 - n], NaN, 'post');
        ft = padarray(ft, [0, 4 - n], NaN, 'post');
      end
      fs = padarray(fs, [0, size(fb,2 ) - size(fs, 2)], NaN, 'post');
      
      % All faces together
      f = [ fb ; fs ; ft ];
      
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Number of faces
      n = obj.NFaces;
      
      % Angle of rotation
      phi = reshape(linspace(0, 2 * pi, n + 1), [], 1);
      phi(end) = [];
      
      % Create unit circle
      X = kron([  1.0 ;  1.0  ], cos(phi));
      Y = kron([  1.0 ;  1.0  ], sin(phi));
      Z = kron([ -0.5 ; + 0.5 ], ones(n, 1));
      
      % Add coordinates into one big matrix
      v = cat( ...
                2 ...
              , obj.Radius(2) * X ...
              , obj.Radius(2) * Y ...
              , obj.Height * Z ...
            );
      % Add vertices of inner surface if needed
      if obj.Radius(1) > 0
        v = cat( ...
            1 ...
          , v ...
          , cat( ...
              2 ...
            , obj.Radius(1) * X ...
            , obj.Radius(1) * Y ...
            , obj.Height * Z ...
          ) ...
        );
      
      end
      
      % Adjust coordinates: scale, rotate, shift
      v = obj.Scale .* v;
      
    end
    
  end
  
end
