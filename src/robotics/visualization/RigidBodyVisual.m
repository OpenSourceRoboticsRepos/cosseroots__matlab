classdef RigidBodyVisual < smms.mixin.Drawable
  %% RIGIDBODYVISUAL
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    Faces    (:, 3) uint32 = zeros(0, 3, 'uint32')
    
    Vertices (:, 3) single = zeros(0, 3, 'uint32')
    
    Tform    (4, 4) double = tformzeros()
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent, SetAccess = protected )
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    DefaultStyling (1, 1) struct
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidBodyVisual(varargin)
      %% RIGIDBODYVISUAL
      
      
      
      obj@smms.mixin.Drawable();
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = cuboid(name, w, d, h, varargin)
      %% CUBOID
      
      
      
      % CUBOID(NAME)
      % CUBOID(NAME, WIDTH)
      % CUBOID(NAME, WIDTH, DEPTH)
      % CUBOID(NAME, WIDTH, DEPTH, HEIGHT)
      narginchk(1, Inf);
      
      % CUBOID(___)
      % OBJ = CUBOID(___)
      nargoutchk(0, 1);
      
      % CUBOID(NAME)
      if nargin < 2 || isempty(w)
        w = 1.0;
      end
      
      % CUBOID(NAME, WIDTH)
      if nargin < 3 || isempty(d)
        d = 1.0;
      end
      
      % CUBOID(NAME, WIDTH, DEPTH)
      if nargin < 4 || isempty(h)
        h = 1.0;
      end
      
      % Build vertices
      v = [ ...
        -1 , +1 , -1 ; ...
        +1 , +1 , -1 ; ...
        +1 , -1 , -1 ; ...
        -1 , -1 , -1 ; ...
        -1 , +1 , +1 ; ...
        +1 , +1 , +1 ; ...
        +1 , -1 , +1 ; ...
        -1 , -1 , +1 ; ...
      ] .* repmat([ w , d , h ] ./ 2, 8, 1);
      
      % Build faces
      f = [ ...
         1, 2 , 3 ; ...
         1, 3 , 4 ; ...
         1, 4 , 8 ; ...
         1, 5 , 2 ; ...
         1, 8 , 5 ; ...
         2, 5 , 6 ; ...
         2, 6 , 7 ; ...
         2, 7 , 3 ; ...
         3, 7 , 8 ; ...
         3, 8 , 4 ; ...
         5, 7 , 6 ; ...
         5, 8 , 7 ; ...
      ];
      
      dfltstylng = struct( ...
          'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
      );
      
      obj = RigidBodyVisual(name, 'Faces', f, 'Vertices', v, 'DefaultStyling', dfltstylng, varargin{:});
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NFaces(obj)
      %% GET.NFACES
      
      
      
      v = size(obj.Faces, 1);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.DefaultStyling(obj, v)
      %% SET.DEFAULTSTYLING
      
      
      
      obj.DefaultStyling = transpose(cat(2, fieldnames(v), struct2cell(v)));
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Sealed , Access = protected )
    
    function hp = drawImpl(obj, cax, varargin)
      %% DRAWIMPL
      
      
      
      hp = hgtransform(cax, 'Matrix', obj.Tform);
      hp_ = patch('Faces', obj.Faces, 'Vertices', obj.Vertices);
      
      set(hp_, 'Parent', hp);
      
    end
    
    
    function drawStyleImpl(obj, hp, varargin)
      %% DRAWSTYLEIMPL
      
      
      
      set(hp.Children(1), varargin{:});
      
    end
    
    
    function s = drawDefaultStyleImpl(obj)
      %% DRAWDEFAULTSTYLEIMPL
      
      
      
      s = obj.DefaultStyling;
      
    end
    
  end
  
end
