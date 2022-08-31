classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipsoid < visualization.shape.SpatialShape
  %% ELLIPSOID
  %
  % ELLIPSOID(RADIUS)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Radius (1, 3) double
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY RADIUS
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 2) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(major, minor1, minor2)
      %% ELLIPSOID
      
      
      
      obj@visualization.shape.SpatialShape();
      
      set( ...
          obj ...
        , 'Radius', [ major , minor1 , minor2 ] ...
        , 'NFaces', 13 ...
      );
      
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
      
      
      
      % SPHERE(RADIUS)
      narginchk(1, 1);
      
      % SPHERE(___)
      % OBJ = SPHERE(___)
      nargoutchk(0, 1);
      
      obj = visualization.shape.Ellipsoid(radius, radius, radius);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% MINORRADIUS
      
      
      
      v = obj.Radius([2,3]);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.NFaces(obj, v)
      %% SET.NFACES
      
      
      
      % Ensure we paint at least 3 faces
      obj.NFaces = max(3, v);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      % Number of faces
      n = obj.NFaces;
      
      % Conventional counter through all adjacent vertices
      fn = reshape(1:n, [], 1);
      fnn = fn + n;
      
      % All faces together
      f = 1 + [ ...
        ... % Bottom triangles
        [ zeros(n, 1) , fn , circshift(fn, -1) , NaN(n, 1) ] ; ...
        ... % Side quadrilaterals
        reshape(permute([ fn , circshift(fn, -1) , circshift(fnn, -1), fnn ] + permute(n * (0:(n-3)), [3, 1, 2]), [1, 3, 2]), [], 4) ; ...
        ... % Top triangles
        [ fn , circshift(fn, -1) , (n + 1) .* ones(n, 1) , NaN(n, 1) ] + ( n * ( n - 2 ) ) ; ...
      ];
      
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Number of faces of sphere
      n = obj.NFaces;
      np1 = n + 1;
      
      % Azimuth angle
      az = linspace(  0     , 2 * pi , np1);
      % Elevation angle
      el = linspace( -pi / 2, +pi / 2, np1);
      % Remove last azimuth angle as we close the faces via patches
      az(end) = [];
      
      % Get a grid of these values
      [az, el] = meshgrid(az, el);
      az = transpose(az);
      el = transpose(el);
      
      % Concatenate all points
      v = cat( ...
          2 ...
        , reshape(obj.Radius(1) .* cos(el) .* cos(az), [], 1) ...
        , reshape(obj.Radius(2) .* cos(el) .* sin(az), [], 1) ...
        , reshape(obj.Radius(3) .* sin(el) .* ones(size(az)), [], 1) ...
      );
      % Remove n-plicate point at bottom
      v(2:n,:) = [];
      % Remove n-plicate point at top
      v((end-(n-1)+1):end,:) = [];
      
    end
    
    
%     function canvasImpl(obj, ax, varargin)
%       %% CANVASIMPL
%       
%       
%       
%       % Create canvas
%       obj.Canvas = patch( ...
%           ax ...
%         , 'Faces', faces(obj) ...
%         , 'Vertices', vertices(obj) ...
%         , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
%         , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
%         , 'LineWidth', 1.5 ...
%       );
%       
%     end
%     
%     
%     function drawImpl(obj, varargin)
%       %% DRAWIMPL
%       
%       
%       
%       % Update canvas
%       set( ...
%           obj.Canvas ...
%         , 'Vertices', vertices(obj) ...
%       );
%       
%     end
    
  end
  
end
