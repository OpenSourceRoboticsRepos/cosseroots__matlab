classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipsoid < visualization.shape.SpatialShape
  %% ELLIPSOID
  %
  % ELLIPSOID(RADIUS)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = protected )
    
    Radius (1, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(major, minor1, minor2)
      %% ELLIPSOID
      
      
      
      obj@visualization.shape.SpatialShape();
      
      obj.Radius = [ major , minor1 , minor2 ];
      
      obj.InertiaTensor = inertia_tensor(obj);
      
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
    
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Number of faces to draw
      n = 13;
      
      % Create canvas
      obj.Canvas = surf( ...
          ax ...
        , NaN(2,2), NaN ...
        , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth', 1.5 ...
        , 'UserData', struct('NFaces', n) ...
      );
      
    end
    
    
    function drawImpl(obj, p, R, varargin)
      %% DRAWIMPL
      
      
      
      % Number of faces
      n = obj.Canvas.UserData.NFaces;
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
      
      % Update canvas
      set( ...
          obj.Canvas ...
        , 'XData', XYZ(:,:,1) ...
        , 'YData', XYZ(:,:,2) ...
        , 'ZData', XYZ(:,:,3) ...
      );
      
    end
    
  end
  
end
