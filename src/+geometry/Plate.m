classdef Plate < geometry.PlanarGeometry
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = protected )
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@geometry.PlanarGeometry();
      
      set( ...
          obj ...
        , 'Width', w ...
        , 'Height', h ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Plate(1.0, 1.0);
      
    end
    
    
    function obj = square(w)
      %% SQUARE
      
      
      
      % SQUARE()
      % SQUARE(W)
      narginchk(0, 1);
      
      % SQUARE(___)
      % OBJ = SQUARE(___)
      nargoutchk(0, 1);
      
      % SQUARE()
      if nargin < 1 || isempty(w)
        w = 1.0;
      end
      
      obj = visualization.shape.Plate(w, w);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function a = areaImpl(obj)
      %% AREA
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      a = w * h;
      
    end
    
    
    function p = planarmomentofareaImpl(obj)
      %% PLANARMOMENTOFAREAIMPL
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      p = 1 / 12 * wh .* diag([ hh , ww ]);
      
      
    end
    
    
    function p = polarmomentofareaImpl(obj)
      %% POLARMOMENTOFAREAIMPL
      
      
      
      w = obj.Width;
      h = obj.Height;
      
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      p = 1 / 6 * wh * ( ww + hh );
      
    end
    
  end
  
end
