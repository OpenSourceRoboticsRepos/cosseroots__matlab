classdef ( Abstract ) Faceted < viz.shape.Shape
  %% FACETED
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Number of faces to draw geometry with
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Faceted()
      %% FACETED
      
      
      
      % Construct object
      obj@viz.shape.Shape();
      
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
      
      
      
      obj.NFaces = max(4, n);
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function f = faces(obj, varargin)
      %% FACES
      
      
      
      f = facesImpl(obj, varargin{:});
      
    end
    
    
    function v = vertices(obj, varargin)
      %% VERTICES
      
      
      
      v = verticesImpl(obj, varargin{:});
      
    end
    
  end
  
  
  
  %% INTERNAL ABSTRACT DRAWING METHODS
  methods ( Abstract , Access = protected )
    
    f = facesImpl(obj, varargin)
      %% FACESIMPL
    
    v = verticesImpl(obj, varargin)
      %% VERTICESIMPL
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function h = setupImpl(obj, varargin)
      %% SETUPIMPL
      
      
      
      % Create a patch object
      h = patch( ...
          'Faces'   , [] ...
        , 'Vertices', NaN(0, 3) ...
      );
      
    end
    
    
    function drawImpl(obj, h, varargin)
      %% DRAWIMPL
      
      
      set( ...
          h ...
        , 'Faces'   , faces(obj, varargin{:}) ...
        , 'Vertices', vertices(obj, varargin{:}) ...
      );
      
    end
    
    
    function redrawImpl(obj, h, varargin)
      %% REDRAWIMPL
      
      
      
      % If the drawable object requires some arguments to its drawing function,
      % then we assume its display to be variable thus we need to redraw it
      if nargin(obj) > 0
        set( ...
            h ...
          , 'Vertices', vertices(obj, varargin{:}) ...
        );
        
      end
      
    end
    
    function s = defaultstyleImpl(~)
      %% DEFAULTSTYLEIMPL
      
      
      
      s = { ...
          'FaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth' , 1.2 ...
      };
      
    end
    
  end
  
end
