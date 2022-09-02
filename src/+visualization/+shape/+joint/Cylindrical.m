classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Cylindrical < visualization.shape.joint.Joint
  %% CYLINDRICAL
  
  
  
  %% READ-ONLY PROPERTIES
  properties
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical()
      %% CYLINDRICAL
      
      
      
      obj@visualization.shape.joint.Joint();
      
      % Set defaults
      set( ...
          obj ...
        , 'NFaces', 13 ...
      );
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.NFaces(obj, n)
      %% SET.NFACES
      
      
      
      obj.NFaces = max(3, n);
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj, q)
      %% FACESIMPL
      
      
      
      % Number of faces
      n = obj.NFaces;
      
      % Some general indices
      fn  = transpose(1:n);
      fnn = fn + n;
      
      % Make faces of outer surface
      fs = [ fn , circshift(fn, -1) , circshift(fnn, -1), fnn ];
      
      % Bottom and top faces
      fb = 1:n;
      ft = fb + n;
      
      fs = padarray(fs, [0, n - 4], NaN, 'post');
      
      % All faces together
      f = [ fb ; fs ; ft ];
      
    end
    
    
    function v = verticesImpl(obj, q)
      %% VERTICESIMPL
      
      
      
      % Joint object
      j = obj.Parent;
      
      % Number of faces
      n = obj.NFaces;
      
      % Angle of rotation
      phi = reshape(linspace(0, 2 * pi, n + 1), [], 1);
      phi(end) = [];
      
      % Create unit circle
      X = kron([ 0.5 ; 0.5 ], cos(phi));
      Y = kron([ 0.5 ; 0.5 ], sin(phi));
      Z = kron([ 0.0 ; 1.0 ], ones(n, 1));
      
      % Vertices of a unit cylinder
      v = [ X , Y , Z ];
      
      % Joint value
      q_ = q(1,1);
      
      % Dimensions of joint
      dims = [ 0.15 , 0.15 , 1.0 ];
      
      %%% Vertices of shaft
      % Scale to size and stretch to length
      v = v .* repmat(dims + [ 1 , 1 , q_ ], 2 * n, 1);
      
      % Shift coordinates so that they lie in the right axis of the joint
      v = circshift(v, find(j.Axis), 2);
      
    end
    
  end
  
end
