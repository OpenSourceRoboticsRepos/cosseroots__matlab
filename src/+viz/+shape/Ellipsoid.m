classdef Ellipsoid < viz.shape.Shape ...
    & viz.shape.Spatial ...
    & viz.shape.Faceted ...
    & geometry.Ellipsoid
  %% CYLINDRICALTUBE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Ellipsoid(varargin)
      %% ELLIPSOID
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      obj@viz.shape.Spatial();
      obj@viz.shape.Faceted();
      obj@geometry.Ellipsoid();
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
      
      end
      
    end
    
  end
  
  
  
  %% INTERNAL DRAWING METHODS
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
      az = reshape(permute(az, [2, 1]), [], 1);
      el = reshape(permute(el, [2, 1]), [], 1);
      % Total number of points
      nr = n * np1;
      
      % Concatenate all points
      v = [ cos(el) .* cos(az) , cos(el) .* sin(az) , sin(el) .* ones(nr, 1) ] .* repmat(obj.Dimensions, nr, 1);
      
      % Remove n-plicate point at bottom
      v(2:n,:) = [];
      % Remove n-plicate point at top
      v((end-(n-1)+1):end,:) = [];
    
    end
    
  end
  
end
