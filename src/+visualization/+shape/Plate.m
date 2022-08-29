classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Plate < visualization.shape.PlanarShape
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@visualization.shape.PlanarShape();
      
      obj.Width  = w;
      obj.Height = h;
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Plate(1.0, 1.0);
      
    end
    
    
    function obj = square(w)
      %% SQUARE
      
      
      
      % SQUARE()
      % SQUARE(W)
      narginchk(0, 1);
      
      % SQUARE(___)
      % OBJ = SQUARE(___)
      nargoutchk(0, 1);
      
      % SQUARE()
      if nargin < 1 || isempty(w)
        w = 1.0;
      end
      
      obj = visualization.shape.Plate(w, w);
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function a = area(obj)
      %% AREA
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      a = w * h;
      
    end
    
    
    function varargout = perimeter(obj, varargin)
      %% PERIMETER
      
      
      
      % PERIMETER(OBJ)
      % PERIMETER(OBJ, ARG1, ...)
      narginchk(1, Inf);
      
      % PERIMETER(___)
      % XY = PERIMETER(___)
      % [X, Y] = PERIMETER(___)
      nargoutchk(0, 2);
      
      w = obj.Width;
      h = obj.Height;
      
      x = [ +1 ; -1 ; -1 ; +1 ; +1 ] .* w / 2;
      y = [ +1 ; +1 ; -1 ; -1 ; +1 ] .* h / 2;
      
      % [X, Y] = PERIMETER(___)
      if nargout > 1
        varargout = { x , y };
        
      % PERIMETER(___)
      % XY = PERIMETER(___)
      else
        varargout = {[ x , y ]};
        
      end
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Access = protected )
    
    function ami = make_planar_second_moment_of_area(obj)
      %% MAKE_PLANAR_SECOND_MOMENT_OF_AREA
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      ami = 1 / 12 * diag([ wh * hh , wh * ww ]);
      
      
    end
    
    
    function pmi = make_polar_second_moment_of_area(obj)
      %% MAKE_POLAR_SECOND_MOMENT_OF_AREA
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      pmi = 1 / 12 * wh * ( ww + hh );
      
    end
    
    
    function hp = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      % DRAWIMPL(OBJ, AX)
      % DRAWIMPL(OBJ, AX, [], ___)
      if nargin < 3 || isempty(p)
        p = zeros(2, 1);
      end
      
      % DRAWIMPL(OBJ, AX, P)
      % DRAWIMPL(OBJ, AX, P, [], ___)
      if nargin < 4 || isempty(R)
        R = eye(2, 2);
      end
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Faces of patch
      f = [ ...
        [1, 2, 3, 4] ; ...
      ];
      
      % Adjust coordinates: scale, rotate, shift
      XYZ = p + ...
        + R * ( obj.Scale .* cat( ...
            1 ...
          , obj.Width  * [ -1 , +1 , +1 , -1 ] ...
          , obj.Height * [ +1 , +1 , -1 , -1 ] ...
        ) ./ 2 ...
      );
      
      % Plot surface
      hp = patch( ...
          ax ...
        , 'Faces', f ...
        , 'Vertices', transpose(XYZ) ...
        , 'FaceColor', color('LightGray') ...
        , 'EdgeColor', color('DarkGray') ...
        , args.Args{:} ...
      );
      
    end
    
    
    function redrawImpl(obj, hp, p, R, varargin)
      %% REDRAWIMPL
    end
    
  end
  
end
