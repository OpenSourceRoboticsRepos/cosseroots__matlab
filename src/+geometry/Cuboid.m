classdef Cuboid < geometry.SpatialGeometry
  %% CUBOID
  %
  % CUBOID(WIDTH, DEPTH, HEIGHT)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = immutable )
    
    Width (1,1) double = 1
    
    Depth (1,1) double = 1
    
    Height (1,1) double = 1
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Cuboid(w, d, h)
      %% CUBOID
      
      
      
      obj@geometry.SpatialGeometry();
      
      obj.Width  = w;
      obj.Depth  = d;
      obj.Height = h;
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = cube(s)
      %% CUBE
      
      
      % CUBE()
      % CUBE(S)
      narginchk(0, 1);
      
      % CUBE(___)
      % OBJ = CUBE(___)
      nargoutchk(0, 1);
      
      % CUBE()
      if nargin < 1 || isempty(s)
        s = 1.0;
      end
      
      obj = geometry.Cuboid(s, s, s);
      
    end
    
  end
  
  
  
  %% GEOMETRY PROPERTIES
  methods ( Access = protected )
  
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      w = obj.Width;
      d = obj.Depth;
      h = obj.Height;
      
      ww = w * w;
      dd = d * d;
      hh = h * h;
      
      it = 1 / 12 * diag([ ww + dd , dd + hh , ww + hh ]);
      
    end
    
  end
  
end
