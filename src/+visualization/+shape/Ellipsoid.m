classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipsoid < visualization.shape.SpatialShape
  %% ELLIPSOID
  %
  % ELLIPSOID(RADIUS)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = immutable )
    
    Radius (1, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(major, minor1, minor2)
      %% ELLIPSOID
      
      
      
      obj@visualization.shape.SpatialShape();
      
      obj.Radius = [ major , minor1 , minor2 ];
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Ellipsoid(1.0, 1.0, 1.0);
      
    end
    
    
    function obj = sphere(radius)
      %% SPHERE
      
      
      
      % SPHERE()
      % SPHERE(RADIUS)
      narginchk(0, 1);
      
      % SPHERE(___)
      % OBJ = SPHERE(___)
      nargoutchk(0, 1);
      
      % SPHERE()
      if nargin < 1 || isempty(radius)
        radius = 1.0;
      end
      
      obj = visualization.shape.Ellipsoid(radius, radius, radius);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      r = obj.Radius;
      a = r(1);
      b = r(2);
      c = r(3);
      
      aa = a * a;
      bb = b * b;
      cc = c * c;
      
      it = 1 / 5 * diag([ bb + cc , aa + cc , aa + bb ]);
      
    end
    
    
    function hp = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      hp = hggroup(ax, 'Tag', 'Ellipsoid');
      
      % Parse variable arguments
      args = KWArgs(varargin{:});
      
      % Get number of faces to draw
      n = pop(args, 'NFaces', 13);
      np1 = n + 1;
      
      % Create unit sphere
      [X, Y, Z] = sphere(n);
      
      % Adjust coordinates: scale, rotate, shift
      XYZ = reshape( ...
          permute( ...
              p + ...
              + R * ( obj.Scale.* reshape( ...
                  permute( ...
                      cat( ...
                          3 ...
                        , obj.Radius(1) * X ...
                        , obj.Radius(2) * Y ...
                        , obj.Radius(3) * Z ...
                      ) ...
                    , [3, 1, 2] ...
                  ) ...
                , 3 ...
                , [] ...
              ) ...
            ) ...
          , [2, 3, 1] ...
        ) ...
        , np1 ...
        , np1 ...
        , 3 ...
      );
      
      % Plot surface
      hs = surf( ...
          ax ...
        , XYZ(:,:,1), XYZ(:,:,2), XYZ(:,:,3) ...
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
      n = pop(args, 'NFaces', 13);
      np1 = n + 1;
      
      % Create unit sphere
      [X, Y, Z] = sphere(n);
      
      % Adjust coordinates: scale, rotate, shift
      XYZ = reshape( ...
          permute( ...
              p + ...
              + R * ( obj.Scale.* reshape( ...
                  permute( ...
                      cat( ...
                          3 ...
                        , obj.Radius(1) * X ...
                        , obj.Radius(2) * Y ...
                        , obj.Radius(3) * Z ...
                      ) ...
                    , [3, 1, 2] ...
                  ) ...
                , 3 ...
                , [] ...
              ) ...
            ) ...
          , [2, 3, 1] ...
        ) ...
        , np1 ...
        , np1 ...
        , 3 ...
      );
      
      % Plot surface
      set( ...
          findobj(hp, 'Type', 'surface') ...
        , 'XData', XYZ(:,:,1) ...
        , 'YData', XYZ(:,:,2) ...
        , 'ZData', XYZ(:,:,3) ...
        , args.Args{:} ...
      );
      
    end
    
  end
  
end
