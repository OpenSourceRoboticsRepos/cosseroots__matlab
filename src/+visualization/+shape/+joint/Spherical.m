classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Spherical < visualization.shape.joint.Joint
  %% SPHERICAL
  
  
  
  %% READ-ONLY PROPERTIES
  properties
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spherical()
      %% SPHERICAL
      
      
      
      obj@visualization.shape.joint.Joint();
      
      % Set defaults
      set( ...
          obj ...
        , 'NFaces', 7 ...
      );
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj, q)
      %% FACESIMPL
      
      
      
      % Number of faces
      n = obj.NFaces;
      
      % Conventional counter through all adjacent vertices
      fn  = reshape(1:n, [], 1);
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
    
    
    function v = verticesImpl(obj, q)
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
      
      % Dimensions of the spherical joint
      dims = [ 0.1 , 0.1 , 0.1 ];
      
      % Concatenate all points
      v = cat( ...
          2 ...
        , reshape(dims(1) .* cos(el) .* cos(az), [], 1) ...
        , reshape(dims(2) .* cos(el) .* sin(az), [], 1) ...
        , reshape(dims(3) .* sin(el) .* ones(size(az)), [], 1) ...
      );
      % Remove n-plicate point at bottom
      v(2:n,:) = [];
      % Remove n-plicate point at top
      v((end-(n-1)+1):end,:) = [];
      
      % Rotate spherical coordinates
      v = v * transpose(quat2rotm(q));
      
    end
    
  end
  
end
