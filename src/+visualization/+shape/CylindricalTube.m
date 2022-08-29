classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) CylindricalTube < visualization.shape.SpatialShape
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RADIUS, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Radius (1, 2) double = [ 0.0 , 1.0 ];
    
    Height (1, 1) double = 1;
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = CylindricalTube(r, h)
      %% CYLINDRICALTUBE
      
      
      
      % CYLINDRICALTUBE(RADIUS, HEIGHT)
      narginchk(2, 2);
      
      % CYLINDRICALTUBE(___)
      % OBJ = CYLINDRICALTUBE(___)
      nargoutchk(0, 1);
      
      obj@visualization.shape.SpatialShape();
      
      obj.Radius = sort(r);
      obj.Height = h;
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.CylindricalTube([0.0 , 1.0], 1.0);
      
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
      
      obj = visualization.shape.CylindricalTube([ 0.0 , radius ], height);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      r = obj.Radius;
      h = obj.Height;
      
      r1 = r(1);
      r2 = r(2);
      
      r1r1 = r1 * r1;
      r2r2 = r2 * r2;
      hh   = h * h;
      
      r1r1_r2r2 = r1r1 + r2r2;
      
      it = 1 / 12 * diag([3 * r1r1_r2r2 + hh , 3 * r1r1_r2r2 + hh , 6 * 3 * r1r1_r2r2 ]);
      
    end
    
    
    function hp = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      hp = hggroup(ax, 'Tag', 'CylindricalTube');
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Get number of faces to draw
      n = pop(args, 'NFaces', 23);
      
      % Some general indices
      fn  = transpose(1:n);
      fnn = fn + n;
      
      % Make faces of outer surface
      fs = [ fn , circshift(fn, -1) , circshift(fnn, -1), fnn];
      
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
      
      % Create surface object
      hs = patch( ...
          ax ...
        , 'Faces', [ fb ; fs ; ft ] ...
        , 'FaceColor', color('LightGray') ...
        , 'EdgeColor', color('DarkGray') ...
        , args.Args{:} ...
      );
      set(hs, 'Parent', hp);
      
      % Redraw object
      redraw(obj, hp, p, R, varargin{:});
      
    end
    
    
    function redrawImpl(obj, hp, p, R, varargin)
      %% REDRAWIMPL
      
      
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Get number of faces to draw
      n = pop(args, 'NFaces', 23);
      
      % Angle of rotation
      phi = linspace(0, 2 * pi, n + 1);
      phi(end) = [];
      
      % Create unit circle
      X = kron([  1.0 ,  1.0  ], cos(phi));
      Y = kron([  1.0 ,  1.0  ], sin(phi));
      Z = kron([ -0.5 , + 0.5 ], ones(1, n));
      
      % Add coordinates into one big matrix
      XYZ = cat( ...
                1 ...
              , obj.Radius(2) * X ...
              , obj.Radius(2) * Y ...
              , obj.Height * Z ...
            );
      % Add vertices of inner surface if needed
      if obj.Radius(1) > 0
        XYZ = [ ...
            XYZ ...
            , cat( ...
                1 ...
              , obj.Radius(1) * X ...
              , obj.Radius(1) * Y ...
              , obj.Height * Z ...
            ) ...
          ];
      end
      % Adjust coordinates: scale, rotate, shift
      XYZ = p + R * ( obj.Scale .* XYZ );
      
      % Update vertices of patch
      set( ...
          findobj(hp, 'Type', 'patch') ...
        , 'Vertices', transpose(XYZ) ...
      );
    
    end
    
  end
  
end
