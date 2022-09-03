classdef CylindricalTube < viz.shape.Shape ...
    & viz.shape.Faceted ...
    & viz.shape.Spatial ...
    & geometry.CylindricalTube
  %% CYLINDRICALTUBE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalTube(varargin)
      %% CYLINDRICALTUBE
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      obj@viz.shape.Faceted();
      obj@viz.shape.Spatial();
      obj@geometry.CylindricalTube();
      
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
      
      % If more than four faces, the side faces need to be padded with zeros
      if n > 4
        fs = [ fs , NaN(size(fs, 1), npad - 4) ];
      end
      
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
