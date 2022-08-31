classdef Cuboid < geometry.SpatialGeometry
  %% CUBOID
  %
  % CUBOID(WIDTH, DEPTH, HEIGHT)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = protected )
    
    Width (1,1) double
    
    Depth (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Cuboid(w, d, h)
      %% CUBOID
      
      
      
      obj@geometry.SpatialGeometry();
      
      set( ...
            obj ...
        , 'Width', w ...
        , 'Depth', d ...
        , 'Height', h ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.Cuboid(1, 1, 1);
      
    end
    
    
    function obj = cube(s)
      %% CUBE
      
      
      
      % CUBE(S)
      narginchk(1, 1);
      
      % CUBE(___)
      % OBJ = CUBE(___)
      nargoutchk(0, 1);
      
      obj = geometry.Cuboid(s, s, s);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      w = obj.Width;
      d = obj.Depth;
      h = obj.Height;
      
      w2 = w * w;
      d2 = d * d;
      h2 = h * h;

      it = 1 / 12 * diag([ h2 + d2 , w2 + h2 , w2 + d2 ]);
      
    end
    
  end
  
end
