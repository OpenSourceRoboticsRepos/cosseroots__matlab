classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) CylindricalTube < geometry.CylindricalTube ...
    & visualization.shape.Shape ...
    & visualization.shape.SpatialShape
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RINNER, ROUTER, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalTube(ri, ro, h)
      %% CYLYNDRICALTUBE
      
      
      
      obj@geometry.CylindricalTube(ri, ro, h);
      obj@visualization.shape.Shape();
      obj@visualization.shape.SpatialShape();
      
      set( ...
          obj ...
        , 'NFaces', 13 ...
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
      
      
      
      % CYLINDER(RADIUS, HEIGHT)
      narginchk(2, 2);
      
      % CYLINDER(___)
      % OBJ = CYLINDER(___)
      nargoutchk(0, 1);
      
      obj = visualization.shape.CylindricalTube(0.0 , radius, height);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.NFaces(obj, n)
      %% SET.NFACES
      
      
      
      obj.NFaces = max(4, n);
      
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
      
      % Inner radius
      ri = obj.Dimensions(1);
      
      % Bottom and top faces
      fb = 1:n;
      ft = fb + n;
      
      % Number of NaN paddings in surface things
      npad = n;
      
      % Add stuff if the inner surface is non-zero
      if ri > 0
        % Add inner surface
        fs = [ ...
          fs ; ...
          fs + 2 * n ; ...
        ];
        
        % Add hole at top and bottom
        fb = [ fb , fb(1) ];
        fb = [ fb , fb + 2 * n ];
        ft = fb + n;
        
        % Padding number changes
        npad = n + n + 2;
        
      end
      
      fs = padarray(fs, [0, npad - 4], NaN, 'post');
      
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
      
      % Get dimensions
      dim = obj.Dimensions;
      ri = dim(1);
      ro = dim(2);
      h  = dim(3);
      
      % Add coordinates into one big matrix
      v = [ X , Y , Z ] .* repmat(dim([2, 2, 3]), 2 * n, 1);
      
      % Add vertices of inner surface if needed
      if ri > 0
        v = [ ...
          v ; ...
          [ X , Y , Z ] .* repmat(dim([1, 1, 3]), 2 * n, 1) ; ...
        ];
      
      end
      
    end
    
  end
  
end
