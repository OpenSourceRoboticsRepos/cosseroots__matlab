classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipse < visualization.shape.PlanarShape
  %% ELLIPSE
  %
  % ELLIPSE(RADIUS)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Radius (1, 2) double
    
  end
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipse(major, minor)
      %% ELLIPSE
      
      
      
      obj@visualization.shape.PlanarShape();
      
      obj.Radius = [ major , minor ];
      
    end
    
  end
  
  
  
  %% GEOMETRIC METHODS
  methods
    
    function moi = moment_of_inertia(obj)
      %% MOMENT_OF_INERTIA
      
      
      
      w = obj.Radius(1);
      d = obj.Radius(2);
      
      moi = 1 / 2 * ( d * d + w * w );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Ellipse(1.0, 1.0);
      
    end
    
    
    function obj = circle(r)
      %% CIRCLE
      
      
      
      obj = visualization.shape.Ellipse(r, r);
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function a = area(obj)
      %% AREA
      
      
      
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      a = pi * r2 * r1;
      
    end
    
    
    function varargout = perimeter(obj, n, varargin)
      %% PERIMETER
      
      
      
      % PERIMETER(OBJ)
      % PERIMETER(OBJ, N, ARG1, ...)
      narginchk(1, Inf);
      
      % PERIMETER(___)
      % XY = PERIMETER(___)
      % [X, Y] = PERIMETER(___)
      nargoutchk(0, 2);
      
      % PERIMETER(OBJ)
      if nargin < 2 || isempty(n)
        n = 37;
        
      end
      
      % Linear space of angle
      t  = reshape(linspace(0, 2 * pi, n), [], 1);
      ct = cos(t);
      st = sin(t);
      
      % Get major and minor axis
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      % Perimeter of inner and outer ring
      x = r1 * ct;
      y = r2 * st;
      
      % [X, Y] = PERIMETER(___)
      if nargout > 1
        varargout = {x, y};
      
      % PERIMETER(___)
      % XY = PERIMETER(___)
      else
        varargout = {[x, y]};
        
      end
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% GET.MINORRADIUS
      
      
      
      v = obj.Radius(2);
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Access = protected )
    
    function ami = make_planar_second_moment_of_area(obj)
      %% MAKE_PLANAR_SECOND_MOMENT_OF_AREA
      
      
      
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      ami = pi / 4 * r1 * r2 * diag([r2 * r2 , r1 * r1]);
      
    end
    
    
    function pmi = make_polar_second_moment_of_area(obj)
      %% MAKE_POLAR_SECOND_MOMENT_OF_AREA
      
      
      
      r  = obj.Radius;
      r1 = r(1);
      r2 = r(2);
      
      pmi = pi / 2 * r1 * r2 * ( r1 * r1 + r2 * r2 );
      
    end
    
    
    function hs = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      hp = hggroup(ax, 'Tag', 'Ellipse');
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Get number of faces to draw
      n = pop(args, 'NFaces', 23);
      
      % Plot surface
      hs = patch( ...
          ax ...
        , 'Faces', 1:n ...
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
      
      % Create unit sphere
      X = cos(phi);
      Y = sin(phi);
      
      % Adjust coordinates: scale, rotate, shift
      XY = p + ...
          + R * ( ...
            obj.Scale .* cat( ...
                1 ...
              , obj.Radius(1) * X ...
              , obj.Radius(2) * Y ...
            ) ...
          );
      
      % Plot surface
      set( ...
          findobj(hp, 'Type', 'patch') ...
        , 'Vertices', transpose(XY) ...
      );
      
    end
    
  end
  
end
